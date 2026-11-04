import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/shape_outlines.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/piece.dart';
import 'package:test/test.dart';
import '../support/tag_cell.dart';

final class _Fill implements IClonable<_Fill> {
  _Fill(this.value);
  int value;

  @override
  _Fill clone() => _Fill(value);
}

void main() {
  group('Piece', () {
    test('should_cover_the_footprint_moved_to_the_anchor_when_placed', () {
      // Arrange
      final piece = Piece<TagCell>(
        ShapeOutlines.parallelogram(2, 1),
        const TagCell('x'),
      );

      // Act
      final cells = piece.cellsAt(const HexCoord(3, 3)).toSet();

      // Assert
      expect(cells, {const HexCoord(3, 3), const HexCoord(4, 3)});
    });

    test('should_return_a_new_piece_and_keep_the_fill_when_rotated', () {
      // Arrange
      final piece = Piece<TagCell>(
        ShapeOutlines.parallelogram(2, 1),
        const TagCell('x'),
      );

      // Act
      final rotated = piece.rotated(1);

      // Assert
      expect(rotated.fill, const TagCell('x'));
      expect(rotated.footprint.cells, {
        const HexCoord(0, 0),
        const HexCoord(1, -1),
      });
      expect(piece.footprint.cells, contains(const HexCoord(1, 0)));
    });

    test('should_cover_the_same_cells_when_rotated_six_steps', () {
      // Arrange
      final piece = Piece<TagCell>(
        ShapeOutlines.triangle(3),
        const TagCell('x'),
      );

      // Act
      final rotated = piece.rotated(6);

      // Assert
      expect(rotated.footprint.cells, piece.footprint.cells);
    });

    test('should_clone_a_clonable_fill_when_cloned', () {
      // Arrange
      final fill = _Fill(1);
      final piece = Piece<_Fill>(ShapeOutlines.hexagon(0), fill);

      // Act
      final copy = piece.clone();
      fill.value = 50;

      // Assert
      expect(copy.fill.value, 1);
    });
  });

  group('GameId', () {
    test('should_expose_its_string_when_created', () {
      // Arrange
      const id = GameId('lines');

      // Act
      final value = id.value;

      // Assert
      expect(value, 'lines');
    });
  });
}
