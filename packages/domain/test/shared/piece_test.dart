import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_shape_cell.dart';
import 'package:domain/geometry/hex_shape_composite.dart';
import '../support/test_shapes.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/piece.dart';
import 'package:test/test.dart';
import '../support/tag_cell.dart';

final class _FakeFill implements IClonable<_FakeFill> {
  _FakeFill(this.value);
  int value;

  @override
  _FakeFill clone() => _FakeFill(value);
}

void main() {
  group('Piece', () {
    test('should_cover_the_footprint_moved_to_the_anchor_when_placed', () {
      // Arrange
      final piece = Piece<FakeTagCell>(
        TestShapes.parallelogram(2, 1),
        const FakeTagCell('x'),
      );

      // Act
      final cells = piece.cellsAt(const HexCoord(3, 3)).toSet();

      // Assert
      expect(cells, {const HexCoord(3, 3), const HexCoord(4, 3)});
    });

    test('should_return_a_new_piece_and_keep_the_fill_when_rotated', () {
      // Arrange
      final piece = Piece<FakeTagCell>(
        TestShapes.parallelogram(2, 1),
        const FakeTagCell('x'),
      );

      // Act
      final rotated = piece.rotated(1);

      // Assert
      expect(rotated.fill, const FakeTagCell('x'));
      expect(rotated.footprint.cells, {
        const HexCoord(0, 0),
        const HexCoord(1, -1),
      });
      expect(piece.footprint.cells, contains(const HexCoord(1, 0)));
    });

    test('should_cover_the_same_cells_when_rotated_six_steps', () {
      // Arrange
      final piece = Piece<FakeTagCell>(
        TestShapes.triangle(3),
        const FakeTagCell('x'),
      );

      // Act
      final rotated = piece.rotated(6);

      // Assert
      expect(rotated.footprint.cells, piece.footprint.cells);
    });

    test('should_clone_a_clonable_fill_when_cloned', () {
      // Arrange
      final fill = _FakeFill(1);
      final piece = Piece<_FakeFill>(TestShapes.hexagon(0), fill);

      // Act
      final copy = piece.clone();
      fill.value = 50;

      // Assert
      expect(copy.fill.value, 1);
    });

    test('should_copy_the_footprint_and_its_parts_when_cloned', () {
      // Arrange
      final footprint = TestShapes.hexagon(1);
      final piece = Piece<_FakeFill>(footprint, _FakeFill(1));

      // Act
      final copy = piece.clone();

      // Assert
      final copied = copy.footprint as HexShapeComposite;
      expect(copied.cells, footprint.cells);
      expect(identical(copied, footprint), isFalse);
      for (var i = 0; i < footprint.children.length; i++) {
        expect(identical(copied.children[i], footprint.children[i]), isFalse);
      }
    });

    test('should_equal_its_clone_when_cloned', () {
      // Arrange
      final piece = Piece<FakeTagCell>(
        TestShapes.hexagon(1),
        const FakeTagCell('a'),
      );

      // Act
      final copy = piece.clone();

      // Assert
      expect(copy, piece);
      expect(copy.hashCode, piece.hashCode);
    });

    test('should_differ_when_the_fill_differs', () {
      // Arrange
      final shape = TestShapes.hexagon(1);

      // Act
      final a = Piece<FakeTagCell>(shape, const FakeTagCell('a'));
      final b = Piece<FakeTagCell>(shape, const FakeTagCell('b'));

      // Assert
      expect(a, isNot(b));
    });
  });

  group('IHexShape', () {
    test('should_be_equal_when_the_cells_match_however_they_are_grouped', () {
      // Arrange
      const a = HexShapeCell(HexCoord(0, 0));
      const b = HexShapeCell(HexCoord(1, 0));

      // Act
      final flat = HexShapeComposite([a, b]);
      final nested = HexShapeComposite([
        HexShapeComposite([a]),
        b,
      ]);

      // Assert
      expect(flat, nested);
      expect(flat.hashCode, nested.hashCode);
      expect(HexShapeComposite([a]), a);
      expect(a, HexShapeComposite([a]));
    });

    test('should_differ_when_the_cells_differ', () {
      // Arrange
      const a = HexShapeCell(HexCoord(0, 0));

      // Act
      final shifted = a.translated(const HexCoord(1, 0));

      // Assert
      expect(shifted, isNot(a));
      expect(HexShapeComposite([a]), isNot(HexShapeComposite([shifted])));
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
