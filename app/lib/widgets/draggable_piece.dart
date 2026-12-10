import 'package:adapters/presenters/piece_view.dart';
import 'package:adapters/presenters/polygon.dart';
import 'package:flutter/material.dart';

import 'board_painter.dart';
import 'i_cell_style.dart';

/// A tray piece the player drags onto the board, in any game that places
/// pieces.
///
/// It is drawn small in the tray and at the board's size while dragged.
/// In the tray it fills the space it is given, with the piece centered and
/// shrunk to fit, and a touch anywhere in that space starts the drag, so a
/// one-cell piece is as easy to pick up as a long one. The finger holds
/// the piece by its middle, a finger's height below it
/// ([dragAnchor]), so the whole piece stays in sight. Where it lands is read
/// from the dragged piece itself, not from the finger: the board finds the
/// cell under the piece's first footprint cell ([firstCellCenter]). The drag
/// carries [slot]. With [verticalOnly], only a drag that starts up or
/// down picks the piece up, so a sideways swipe over it can scroll what
/// holds it.
final class DraggablePiece extends StatelessWidget {
  /// Creates the draggable [piece] of tray [slot], painted with [color] in
  /// [style], [traySize] pixels per layout unit in the tray and
  /// [boardScale] while dragged.
  const DraggablePiece({
    super.key,
    required this.piece,
    required this.slot,
    required this.color,
    required this.style,
    required this.traySize,
    required this.boardScale,
    this.verticalOnly = false,
  });

  /// The piece to drag.
  final PieceView piece;

  /// The tray slot the drag carries.
  final int slot;

  /// The piece's color.
  final Color color;

  /// How each of its cells is drawn: the board's style.
  final ICellStyle style;

  /// Pixels per layout unit in the tray.
  final double traySize;

  /// Pixels per layout unit on the board, the size of the dragged piece.
  final double boardScale;

  /// Whether only a drag that starts up or down picks the piece up.
  final bool verticalOnly;

  /// How far below the dragged piece's lowest edge the finger is, in
  /// pixels: about a fingertip, so the finger never covers the piece.
  static const double _lift = 40;

  /// Where the finger holds a piece dragged at [scale], measured from the
  /// dragged piece's top-left corner: centered across it, [_lift] pixels
  /// below it.
  static Offset dragAnchor(PieceView piece, double scale) {
    final size = BoardPainter.boundsOf(piece.cells).size * scale;
    return Offset(size.width / 2, size.height + _lift);
  }

  /// Where, on a piece dragged at [scale], the center of its first
  /// footprint cell is, measured from the dragged piece's top-left corner;
  /// a screen adds it to the drop's position to find the cell it lands on.
  static Offset firstCellCenter(PieceView piece, double scale) {
    final bounds = BoardPainter.boundsOf(piece.cells);
    final first = BoardPainter.boundsOf([piece.cells.first]).center;
    return (first - bounds.topLeft) * scale;
  }

  @override
  Widget build(BuildContext context) => Draggable<int>(
    data: slot,
    affinity: verticalOnly ? Axis.vertical : null,
    dragAnchorStrategy: (_, _, _) => dragAnchor(piece, boardScale),
    // Flutter looks for the board under the finger, which is below the
    // piece; this moves that look to the piece's first cell, so a drop on
    // the board's lowest row still reaches the board.
    feedbackOffset:
        firstCellCenter(piece, boardScale) - dragAnchor(piece, boardScale),
    // The whole tray space starts a drag, not only the painted cells.
    hitTestBehavior: HitTestBehavior.opaque,
    feedback: _drawn(boardScale),
    childWhenDragging: Opacity(opacity: 0.3, child: _inTray()),
    child: _inTray(),
  );

  /// The piece as the tray shows it: centered in the space the tray gives
  /// it, and shrunk when it does not fit.
  Widget _inTray() => SizedBox.expand(
    child: Center(
      child: FittedBox(fit: BoxFit.scaleDown, child: _drawn(traySize)),
    ),
  );

  Widget _drawn(double scale) {
    final bounds = BoardPainter.boundsOf(piece.cells);
    return CustomPaint(
      size: bounds.size * scale,
      painter: _PiecePainter(
        cells: piece.cells,
        color: color,
        style: style,
        scale: scale,
        topLeft: bounds.topLeft,
      ),
    );
  }
}

/// Paints a piece's cells, every one in the piece's color.
final class _PiecePainter extends CustomPainter {
  _PiecePainter({
    required this.cells,
    required this.color,
    required this.style,
    required this.scale,
    required this.topLeft,
  });

  /// The piece's cells, in layout units.
  final List<Polygon> cells;

  /// The color of every cell.
  final Color color;

  /// How each cell is drawn.
  final ICellStyle style;

  /// Pixels per layout unit.
  final double scale;

  /// The layout point at the canvas' top-left corner.
  final Offset topLeft;

  @override
  void paint(Canvas canvas, Size size) {
    for (final cell in cells) {
      style.paintCell(canvas, BoardPainter.pathOf(cell, scale, topLeft), color);
    }
  }

  @override
  bool shouldRepaint(_PiecePainter oldDelegate) =>
      oldDelegate.cells != cells ||
      oldDelegate.color != color ||
      oldDelegate.style != style ||
      oldDelegate.scale != scale ||
      oldDelegate.topLeft != topLeft;
}
