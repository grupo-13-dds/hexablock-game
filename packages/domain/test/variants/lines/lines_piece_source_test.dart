import 'package:domain/shared/seeded_random.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_piece_source.dart';
import 'package:test/test.dart';

void main() {
  group('LinesPieceSource', () {
    test('should_deal_only_catalog_pieces_when_drawing_many_times', () {
      // Rule: LIN-03.
      // Arrange
      final source = LinesPieceSource();
      final random = SeededRandom(3);

      // Act
      final pieces = [for (var i = 0; i < 200; i++) source.next(random)];

      // Assert: six pieces, one per color, sizes 1 to 5
      expect(pieces.map((p) => p.fill).toSet(), {
        Color.red,
        Color.orange,
        Color.yellow,
        Color.green,
        Color.blue,
        Color.purple,
      });
      expect(
        pieces.map((p) => p.footprint.size),
        everyElement(inInclusiveRange(1, 5)),
      );
    });

    test('should_deal_the_same_pieces_when_the_seed_is_the_same', () {
      // Rule: LIN-11.
      // Arrange
      final first = LinesPieceSource();
      final second = LinesPieceSource();
      final randomA = SeededRandom(8);
      final randomB = SeededRandom(8);

      // Act
      final a = [for (var i = 0; i < 20; i++) first.next(randomA).fill];
      final b = [for (var i = 0; i < 20; i++) second.next(randomB).fill];

      // Assert
      expect(a, b);
    });
  });
}
