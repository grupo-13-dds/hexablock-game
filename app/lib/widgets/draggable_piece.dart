import 'package:adapters/presenters/piece_view.dart';
import 'package:flutter/material.dart';

import 'board_painter.dart';

/// A tray piece the player drags onto the board, in any game that places
/// pieces.
///
/// It is drawn small in the tray and at the board's size while dragged.
/// The finger holds the piece by its first footprint cell, whose center
/// stays under the finger, so the board can tell which of its cells that
/// footprint cell was dropped on ([grabPoint]). The drag carries [slot].
final class DraggablePiece extends StatelessWidget {
  /// Creates the draggable [piece] of tray [slot], painted with [color],
  /// [traySize] pixels per layout unit in the tray and [boardScale] while
  /// dragged.
  const DraggablePiece({
    super.key,
    required this.piece,
    required this.slot,
    required this.color,
    required this.traySize,
    required this.boardScale,
  });

  /// The piece to drag.
  final PieceView<Object> piece;

  /// The tray slot the drag carries.
  final int slot;

  /// The piece's color.
  final Color color;

  /// Pixels per layout unit in the tray.
  final double traySize;

  /// Pixels per layout unit on the board, the size of the dragged piece.
  final double boardScale;

  /// Where, on a piece dragged at [scale], the center of its first
  /// footprint cell is, measured from the dragged piece's top-left corner.
  static Offset grabPoint(PieceView<Object> piece, double scale) {
    final bounds = BoardPainter.boundsOf(piece.cells);
    final first = BoardPainter.boundsOf([piece.cells.first]).center;
    return (first - bounds.topLeft) * scale;
  }

  @override
  Widget build(BuildContext context) => Draggable<int>(
    data: slot,
    dragAnchorStrategy: (_, _, _) => grabPoint(piece, boardScale),
    feedback: _drawn(boardScale),
    childWhenDragging: Opacity(opacity: 0.3, child: _drawn(traySize)),
    child: _drawn(traySize),
  );

  Widget _drawn(double scale) {
    final bounds = BoardPainter.boundsOf(piece.cells);
    return CustomPaint(
      size: bounds.size * scale,
      painter: BoardPainter(
        cells: piece.cells,
        fillOf: (_) => color,
        scale: scale,
        topLeft: bounds.topLeft,
      ),
    );
  }
}
