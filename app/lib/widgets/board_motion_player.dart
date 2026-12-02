import 'package:adapters/presenters/cell_fill.dart';
import 'package:adapters/presenters/cell_transfer.dart';
import 'package:adapters/presenters/i_motion_player.dart';
import 'package:flutter/material.dart';

import 'board_painter.dart';

/// Plays a board's motions, one at a time, over the board as it is drawn.
///
/// The frameworks layer's [IMotionPlayer]: each motion runs one short
/// animation, and `BoardPainter` repaints on every tick and draws the
/// motion on top of the cells through [paintOn]. Only one kind of motion
/// runs at a time, so the lists of the others are empty and draw nothing.
final class BoardMotionPlayer extends ChangeNotifier implements IMotionPlayer {
  /// Creates the player, ticking with [vsync].
  BoardMotionPlayer(TickerProvider vsync)
    : _controller = AnimationController(vsync: vsync, duration: _length) {
    _controller.addListener(notifyListeners);
  }

  /// How long one motion lasts.
  static const Duration _length = Duration(milliseconds: 220);

  final AnimationController _controller;
  List<CellFill> _appearing = const [];
  List<int> _vanishing = const [];
  List<CellTransfer> _moving = const [];
  List<int> _pulsing = const [];

  @override
  Future<void> appear(List<CellFill> cells) => _run(() => _appearing = cells);

  @override
  Future<void> vanish(List<int> cells) => _run(() => _vanishing = cells);

  @override
  Future<void> move(List<CellTransfer> transfers) =>
      _run(() => _moving = transfers);

  @override
  Future<void> pulse(List<int> cells) => _run(() => _pulsing = cells);

  /// Draws the running motion on [canvas], over the cells [board] drew;
  /// [colorOf] gives a palette fill's color.
  void paintOn(
    Canvas canvas,
    BoardPainter board,
    Color Function(int fill) colorOf,
  ) {
    final outlineOf = board.outlineOf;
    final centerOf = board.centerOf;
    final fillOf = board.fillOf;
    final t = Curves.easeOut.transform(_controller.value);
    for (final fill in _appearing) {
      final center = centerOf(fill.cell);
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..scale(t)
        ..translate(-center.dx, -center.dy)
        ..drawPath(outlineOf(fill.cell), Paint()..color = colorOf(fill.fill))
        ..restore();
    }
    for (final cell in _vanishing) {
      canvas.drawPath(
        outlineOf(cell),
        Paint()..color = Colors.white.withValues(alpha: t),
      );
    }
    for (final transfer in _moving) {
      final from = centerOf(transfer.from);
      final to = centerOf(transfer.to);
      final radius = outlineOf(transfer.from).getBounds().shortestSide / 3;
      canvas.drawCircle(
        from + (to - from) * t,
        radius,
        Paint()..color = fillOf(transfer.from),
      );
    }
    for (final cell in _pulsing) {
      canvas.drawPath(
        outlineOf(cell),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - t)
          ..color = Colors.black54,
      );
    }
  }

  /// Runs one motion: [start] sets what it animates, the controller runs
  /// once, and the lists are emptied when it is over or the screen closed.
  Future<void> _run(void Function() start) async {
    start();
    try {
      await _controller.forward(from: 0).orCancel;
    } on TickerCanceled {
      // The screen closed during the motion: nothing is left to draw.
    } finally {
      _appearing = const [];
      _vanishing = const [];
      _moving = const [];
      _pulsing = const [];
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
