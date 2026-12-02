import 'package:adapters/presenters/cell_fill.dart';
import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_transfer.dart';
import 'package:adapters/presenters/i_motion_player.dart';
import 'package:flutter/material.dart';

import 'board_painter.dart';

/// Plays a board's motions, one at a time, over the board as it is drawn.
///
/// The frameworks layer's [IMotionPlayer]: each motion runs one short
/// animation, and `BoardPainter` repaints on every tick and draws the
/// motions on top of the cells through [paintOn]. A finished motion stays
/// drawn at its end, so the board does not fall back to the position
/// before the move between beats, until the screen shows the new match and
/// calls [clear]. Once the screen is closed, a motion completes at once.
final class BoardMotionPlayer extends ChangeNotifier implements IMotionPlayer {
  /// Creates the player, ticking with [vsync].
  BoardMotionPlayer(TickerProvider vsync)
    : _controller = AnimationController(vsync: vsync, duration: _length) {
    _controller.addListener(notifyListeners);
  }

  /// How long one motion lasts.
  static const Duration _length = Duration(milliseconds: 220);

  /// The color every screen gives an empty cell.
  static final Color _empty = Colors.grey.shade300;

  final AnimationController _controller;
  bool _disposed = false;

  // The running motion's cells, drawn at the controller's progress.
  List<CellFill> _appearing = const [];
  List<CellKey> _vanishing = const [];
  List<CellTransfer> _moving = const [];
  List<CellKey> _pulsing = const [];

  // The finished motions' cells, drawn at their end until [clear].
  List<CellFill> _appeared = const [];
  List<CellKey> _vanished = const [];
  List<CellTransfer> _moved = const [];

  @override
  Future<void> appear(List<CellFill> cells) => _run(() => _appearing = cells);

  @override
  Future<void> vanish(List<CellKey> cells) => _run(() => _vanishing = cells);

  @override
  Future<void> move(List<CellTransfer> transfers) =>
      _run(() => _moving = transfers);

  @override
  Future<void> pulse(List<CellKey> cells) => _run(() => _pulsing = cells);

  /// Forgets every finished motion: the screen now shows the match they led
  /// to.
  void clear() {
    _appeared = const [];
    _vanished = const [];
    _moved = const [];
    if (!_disposed) notifyListeners();
  }

  /// Draws the motions on [canvas], over the cells [board] drew; [colorOf]
  /// gives a palette fill's color.
  void paintOn(
    Canvas canvas,
    BoardPainter board,
    Color Function(int fill) colorOf,
  ) {
    final t = Curves.easeOut.transform(_controller.value);
    _paintMoves(canvas, board, _moved, 1);
    _paintMoves(canvas, board, _moving, t);
    _paintFills(canvas, board, colorOf, _appeared, 1);
    _paintFills(canvas, board, colorOf, _appearing, t);
    _paintVanished(canvas, board, _vanished, 1);
    _paintVanished(canvas, board, _vanishing, t);
    for (final cell in _pulsing) {
      canvas.drawPath(
        board.outlineOf(cell),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - t)
          ..color = Colors.black54,
      );
    }
  }

  /// Draws [fills], each grown to [progress] around its cell's center.
  void _paintFills(
    Canvas canvas,
    BoardPainter board,
    Color Function(int fill) colorOf,
    List<CellFill> fills,
    double progress,
  ) {
    for (final fill in fills) {
      final center = board.centerOf(fill.cell);
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..scale(progress)
        ..translate(-center.dx, -center.dy)
        ..drawPath(
          board.outlineOf(fill.cell),
          Paint()..color = colorOf(fill.fill),
        )
        ..restore();
    }
  }

  /// Draws [cells] emptied [progress] of the way.
  void _paintVanished(
    Canvas canvas,
    BoardPainter board,
    List<CellKey> cells,
    double progress,
  ) {
    for (final cell in cells) {
      canvas.drawPath(
        board.outlineOf(cell),
        Paint()..color = _empty.withValues(alpha: progress),
      );
    }
  }

  /// Draws what each transfer moves [progress] of the way, its first cell
  /// already empty.
  void _paintMoves(
    Canvas canvas,
    BoardPainter board,
    List<CellTransfer> transfers,
    double progress,
  ) {
    for (final transfer in transfers) {
      canvas.drawPath(board.outlineOf(transfer.from), Paint()..color = _empty);
    }
    for (final transfer in transfers) {
      final from = board.centerOf(transfer.from);
      final to = board.centerOf(transfer.to);
      canvas.drawCircle(
        from + (to - from) * progress,
        board.outlineOf(transfer.from).getBounds().shortestSide / 3,
        Paint()..color = board.fillOf(transfer.from),
      );
    }
  }

  /// Runs one motion: [start] sets what it animates, the controller runs
  /// once, and the motion is kept drawn at its end. On a closed screen it
  /// does nothing.
  Future<void> _run(void Function() start) async {
    if (_disposed) return;
    start();
    try {
      await _controller.forward(from: 0).orCancel;
    } on TickerCanceled {
      // The screen closed during the motion: nothing is left to draw.
    } finally {
      _appeared = [..._appeared, ..._appearing];
      _vanished = [..._vanished, ..._vanishing];
      _moved = [..._moved, ..._moving];
      _appearing = const [];
      _vanishing = const [];
      _moving = const [];
      _pulsing = const [];
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _controller.dispose();
    super.dispose();
  }
}
