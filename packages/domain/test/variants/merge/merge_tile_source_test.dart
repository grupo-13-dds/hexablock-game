import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/variants/merge/merge_tile_source.dart';
import 'package:test/test.dart';

/// Returns 0, 1, 2, … in turn, so drawing `max` times visits every outcome
/// exactly once and the odds can be read off exactly. Its seed is fixed.
final class _FakeEveryValue implements IRandomSource {
  final List<int> asked = [];
  int _next = 0;

  @override
  int get seed => 0;

  @override
  int get step => 0;

  @override
  IRandomSource at({required int seed, required int step}) => this;

  @override
  int nextInt(int max) {
    asked.add(max);
    return _next++ % max;
  }

  /// A scripted source is shared, not copied: a copy would restart the
  /// script the test is reading.
  @override
  IRandomSource clone() => this;
}

void main() {
  group('MergeTileSource', () {
    test('should_deal_only_twos_and_fours_when_drawing_many_times', () {
      // Rule: MRG-05.
      // Arrange
      final source = MergeTileSource();
      final random = SeededRandom(5);

      // Act
      final values = [for (var i = 0; i < 1000; i++) source.next(random).value];

      // Assert: 9:1 odds, so twos clearly outnumber fours
      expect(values.toSet(), {2, 4});
      expect(
        values.where((v) => v == 2).length,
        greaterThan(values.length ~/ 2),
      );
    });

    test(
      'should_spawn_a_two_nine_times_in_ten_and_a_four_once_when_each_outcome_is_drawn_once',
      () {
        // Rule: MRG-05.
        // Arrange
        final source = MergeTileSource();
        final random = _FakeEveryValue();

        // Act: one draw for each of the ten possible outcomes.
        final values = [for (var i = 0; i < 10; i++) source.next(random).value];

        // Assert
        expect(random.asked, everyElement(10));
        expect(values.where((v) => v == 2), hasLength(9));
        expect(values.where((v) => v == 4), hasLength(1));
      },
    );

    test('should_never_be_exhausted_when_it_has_spawned_many_tiles', () {
      // Rule: MRG-05.
      // Arrange
      final source = MergeTileSource();
      final random = SeededRandom(4);

      // Act
      for (var i = 0; i < 50; i++) {
        source.next(random);
      }

      // Assert
      expect(source.isExhausted, isFalse);
    });

    test('should_spawn_the_same_tiles_when_a_copy_draws_the_same_numbers', () {
      // Rule: MRG-11.
      // Arrange
      final source = MergeTileSource();
      final copy = source.clone();
      final copyRandom = _FakeEveryValue();
      final sourceRandom = _FakeEveryValue();

      // Act: each side visits all ten outcomes, in the same order.
      final fromCopy = [for (var i = 0; i < 10; i++) copy.next(copyRandom)];
      final fromSource = [
        for (var i = 0; i < 10; i++) source.next(sourceRandom),
      ];

      // Assert: a new object with the same odds.
      expect(identical(copy, source), isFalse);
      expect(fromCopy, fromSource);
    });
  });
}
