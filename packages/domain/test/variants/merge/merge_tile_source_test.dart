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
  });
}
