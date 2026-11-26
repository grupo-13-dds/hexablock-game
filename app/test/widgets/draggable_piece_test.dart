import 'package:adapters/presenters/cell_view.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/piece_view.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/board_painter.dart';
import 'package:hexablock/widgets/draggable_piece.dart';

/// A line of three cells along q, drawn with the hex layout.
final _line = PieceView<int>([
  for (var q = 0; q < 3; q++)
    CellView(HexCoord(q, 0), const HexBoardLayout().cornersOf(HexCoord(q, 0))),
], 0);

const _scale = 20.0;

void main() {
  group('DraggablePiece', () {
    test('should_hold_the_piece_by_its_middle_when_dragged', () {
      // Arrange
      final size = BoardPainter.boundsOf(_line.cells).size * _scale;

      // Act
      final anchor = DraggablePiece.dragAnchor(_line, _scale);

      // Assert
      expect(anchor.dx, closeTo(size.width / 2, 0.001));
    });

    test('should_hold_the_piece_above_the_finger_when_dragged', () {
      // Arrange
      final size = BoardPainter.boundsOf(_line.cells).size * _scale;

      // Act
      final anchor = DraggablePiece.dragAnchor(_line, _scale);

      // Assert: the finger is below the piece's lowest edge.
      expect(anchor.dy, greaterThan(size.height));
    });

    test('should_place_the_first_cell_where_it_is_drawn_when_dropped', () {
      // Arrange: the first cell is the leftmost hexagon of the line.
      final bounds = BoardPainter.boundsOf(_line.cells);

      // Act
      final first = DraggablePiece.firstCellCenter(_line, _scale);

      // Assert
      expect(
        first,
        (BoardPainter.boundsOf([_line.cells.first]).center - bounds.topLeft) *
            _scale,
      );
    });
  });
}
