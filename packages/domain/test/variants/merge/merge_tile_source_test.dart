import 'package:domain/shared/seeded_random.dart';
import 'package:domain/variants/merge/merge_tile_source.dart';
import 'package:test/test.dart';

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
  });
}
