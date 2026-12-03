import 'dart:math';

import 'package:adapters/presenters/cell_fill.dart';
import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_transfer.dart';
import 'package:adapters/presenters/i_motion_player.dart';
import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'board_painter.dart';

/// Plays a board's motions, one at a time, over the board as it is drawn.
///
/// The frameworks layer's [IMotionPlayer]: each motion runs one short
/// animation; [over] paints the board once and the motions on a layer of
/// their own above it, repainted on every tick through [paintOn]. A moved cell carries its
/// fill and its label, so a Merge tile slides with its number. A finished
/// motion stays drawn at its end, so the board does not fall back to the
/// position before the move between beats, until the screen shows the new
/// match and calls [clear]. Once the screen is closed, a motion completes
/// at once.
final class BoardMotionPlayer extends ChangeNotifier implements IMotionPlayer {
  /// Creates the player, ticking with [vsync]; an emptied cell is drawn
  /// in [empty], the board's empty-cell color, and each motion lasts
  /// [length].
  BoardMotionPlayer(
    TickerProvider vsync, {
    required Color empty,
    Duration length = const Duration(milliseconds: 220),
  }) : _empty = empty,
       _controller = AnimationController(vsync: vsync, duration: length) {
    _controller.addListener(notifyListeners);
  }

  final Color _empty;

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

  /// A clear takes twice a motion's length, so its sweep can be followed.
  @override
  Future<void> vanish(List<CellKey> cells, int lines) => _run(() {
    _vanishing = cells;
    _combo = _comboWordOf(lines);
  }, stretch: 2);

  /// The word a clear of [lines] lines shows: none for one line.
  static String _comboWordOf(int lines) => switch (lines) {
    <= 1 => '',
    2 => 'Nice!',
    3 => 'Great!',
    _ => 'Superb!',
  };

  /// The word the running clear shows, empty for none.
  String _combo = '';

  @override
  Future<void> move(List<CellTransfer> transfers) =>
      _run(() => _moving = transfers);

  @override
  Future<void> pulse(List<CellKey> cells) => _run(() => _pulsing = cells);

  /// [board] with the motions over it and [child] on top.
  ///
  /// The board is painted once and kept (its glow is the costly part); the
  /// motions are painted on a layer of their own, the only one repainted on
  /// each tick, and opening a screen does not repaint the board on every
  /// frame of its page transition. [colorOf] gives a palette fill's color
  /// and [labelOf] its label, none by default.
  Widget over(
    BoardPainter board,
    Color Function(int fill) colorOf, {
    String Function(int fill) labelOf = _noLabel,
    required Widget child,
  }) => RepaintBoundary(
    child: CustomPaint(
      painter: board,
      isComplex: true,
      child: RepaintBoundary(
        child: CustomPaint(
          foregroundPainter: _MotionLayer(this, board, colorOf, labelOf),
          child: child,
        ),
      ),
    ),
  );

  /// Forgets every finished motion: the screen now shows the match they led
  /// to.
  void clear() {
    _appeared = const [];
    _vanished = const [];
    _moved = const [];
    if (!_disposed) notifyListeners();
  }

  /// Draws the motions on [canvas], over the cells [board] drew; [colorOf]
  /// gives a palette fill's color and [labelOf] its label, none by default.
  void paintOn(
    Canvas canvas,
    BoardPainter board,
    Color Function(int fill) colorOf, {
    String Function(int fill) labelOf = _noLabel,
  }) {
    final t = Curves.easeOut.transform(_controller.value);
    _paintMoves(canvas, board, _moved, 1);
    _paintMoves(canvas, board, _moving, t);
    _paintFills(canvas, board, colorOf, labelOf, _appeared, 1);
    _paintFills(canvas, board, colorOf, labelOf, _appearing, t);
    _paintVanished(canvas, board, colorOf, _vanished, 1);
    _paintVanished(canvas, board, colorOf, _vanishing, t);
    _paintCombo(canvas, board, _vanishing, t);
    for (final cell in _pulsing) {
      canvas.drawPath(
        board.outlineOf(cell),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - t)
          ..color = Colors.white70,
      );
    }
  }

  static String _noLabel(int fill) => '';

  /// How much larger than its cell a new cell lands, before it settles.
  static const double _landing = 0.15;

  /// Draws [fills] landing: each starts [_landing] larger than its cell,
  /// in full color over what the cell showed, and settles to its size as
  /// [progress] goes to 1. It is clipped to its cell, so a landing cell
  /// never covers its neighbours' edges.
  void _paintFills(
    Canvas canvas,
    BoardPainter board,
    Color Function(int fill) colorOf,
    String Function(int fill) labelOf,
    List<CellFill> fills,
    double progress,
  ) {
    for (final fill in fills) {
      final center = board.centerOf(fill.cell);
      canvas
        ..save()
        ..clipPath(board.outlineOf(fill.cell))
        ..translate(center.dx, center.dy)
        ..scale(1 + _landing * (1 - progress))
        ..translate(-center.dx, -center.dy);
      board.style.paintCell(
        canvas,
        board.outlineOf(fill.cell),
        colorOf(fill.fill),
      );
      board.paintLabel(canvas, labelOf(fill.fill), center);
      canvas.restore();
    }
  }

  /// Draws [cells] cleared by a bar of light that runs along the cleared
  /// line's own axis, [progress] of the way, as on the look's proposal: as
  /// the bar reaches a cell, the cell brightens in its own color, swells
  /// and dissolves into sparks, leaving it empty. The axis is the one
  /// between the two cells farthest apart, so a diagonal line is swept
  /// diagonally. [colorOf] gives a just-landed cell's color.
  void _paintVanished(
    Canvas canvas,
    BoardPainter board,
    Color Function(int fill) colorOf,
    List<CellKey> cells,
    double progress,
  ) {
    if (cells.isEmpty) return;
    final centers = [for (final cell in cells) board.centerOf(cell)];
    var from = centers.first;
    var to = centers.first;
    for (final a in centers) {
      for (final b in centers) {
        if ((b - a).distance > (to - from).distance) {
          from = a;
          to = b;
        }
      }
    }
    final length = (to - from).distance;
    final axis = length == 0 ? const Offset(1, 0) : (to - from) / length;
    final cell = board.outlineOf(cells.first).getBounds().shortestSide;
    final bar = -cell + (length + 2 * cell) * progress;
    for (var i = 0; i < cells.length; i++) {
      final along =
          (centers[i] - from).dx * axis.dx + (centers[i] - from).dy * axis.dy;
      final phase = ((bar - along + cell / 2) / cell).clamp(0.0, 1.0);
      if (phase == 0) continue;
      final outline = board.outlineOf(cells[i]);
      board.style.paintCell(canvas, outline, _empty);
      if (phase < 1) {
        _flare(
          canvas,
          board,
          outline,
          _colorOf(board, colorOf, cells[i]),
          phase,
        );
      }
    }
    if (progress <= 0 || progress >= 1) return;
    final at = from + axis * bar;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(atan2(axis.dy, axis.dx))
      ..drawRect(
        Rect.fromCenter(center: Offset.zero, width: 14, height: cell * 1.6),
        Paint()..color = Colors.white.withValues(alpha: 0.25),
      )
      ..drawRect(
        Rect.fromCenter(center: Offset.zero, width: 5, height: cell * 1.3),
        Paint()..color = Colors.white.withValues(alpha: 0.95),
      )
      ..restore();
  }

  /// The color [cell] shows before it is cleared: the one it just landed
  /// with, or the board's.
  Color _colorOf(
    BoardPainter board,
    Color Function(int fill) colorOf,
    CellKey cell,
  ) {
    for (final fill in _appeared.reversed) {
      if (fill.cell == cell) return colorOf(fill.fill);
    }
    return board.fillOf(cell);
  }

  /// The running clear's combo word over [cells], popping in and rising
  /// as [progress] goes to 1.
  void _paintCombo(
    Canvas canvas,
    BoardPainter board,
    List<CellKey> cells,
    double progress,
  ) {
    if (_combo.isEmpty || cells.isEmpty) return;
    final bounds = [
      for (final cell in cells) board.outlineOf(cell).getBounds(),
    ].reduce((a, b) => a.expandToInclude(b));
    final pop = Curves.easeOutBack.transform(min(1, progress * 2.5));
    final text = TextPainter(
      text: TextSpan(
        text: _combo,
        style: TextStyle(
          color: Colors.white,
          fontFamily: GameTheme.displayFont,
          fontVariations: const [FontVariation.weight(700)],
          fontSize: board.scale * 2.2,
          shadows: const [Shadow(color: Color(0xFF3DFFD0), blurRadius: 12)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final at = Offset(
      bounds.center.dx,
      bounds.top - text.height * 0.6 - board.scale * 2 * progress,
    );
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(pop)
      ..translate(-text.width / 2, -text.height / 2);
    text.paint(canvas, Offset.zero);
    canvas.restore();
    text.dispose();
  }

  /// The cell [outline] in [color] as the light passes it, [phase] of the
  /// way: it brightens, swells by a third and fades, while five sparks fly
  /// out of it.
  void _flare(
    Canvas canvas,
    BoardPainter board,
    Path outline,
    Color color,
    double phase,
  ) {
    final box = outline.getBounds();
    final center = box.center;
    final fade = 1 - phase;
    canvas
      ..saveLayer(
        box.inflate(box.width),
        Paint()..color = Color.fromRGBO(0, 0, 0, fade),
      )
      ..translate(center.dx, center.dy)
      ..scale(1 + 0.35 * phase)
      ..translate(-center.dx, -center.dy);
    board.style.paintCell(canvas, outline, color);
    canvas
      ..drawPath(
        outline,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.7 * min(1, phase * 2.8)),
      )
      ..restore();
    final glow = Paint()..color = Colors.white.withValues(alpha: 0.3 * fade);
    final spark = Paint()..color = Colors.white.withValues(alpha: fade);
    for (var i = 0; i < 5; i++) {
      final angle = 2 * pi * i / 5 + 0.6;
      final at =
          center +
          Offset(cos(angle), sin(angle)) * box.width * (0.5 + 0.6 * phase);
      canvas
        ..drawCircle(at, box.width * 0.11, glow)
        ..drawCircle(at, box.width * 0.05, spark);
    }
  }

  /// Draws each transfer's cell, its fill and its label, moved [progress]
  /// of the way, its first cell already empty.
  void _paintMoves(
    Canvas canvas,
    BoardPainter board,
    List<CellTransfer> transfers,
    double progress,
  ) {
    for (final transfer in transfers) {
      board.style.paintCell(canvas, board.outlineOf(transfer.from), _empty);
    }
    for (final transfer in transfers) {
      final from = board.centerOf(transfer.from);
      final shift = (board.centerOf(transfer.to) - from) * progress;
      board.style.paintCell(
        canvas,
        board.outlineOf(transfer.from).shift(shift),
        board.fillOf(transfer.from),
      );
      board.paintLabel(canvas, board.labelOf(transfer.from), from + shift);
    }
  }

  /// Runs one motion: [start] sets what it animates, the controller runs
  /// once, and the motion is kept drawn at its end. On a closed screen it
  /// does nothing.
  Future<void> _run(void Function() start, {int stretch = 1}) async {
    if (_disposed) return;
    start();
    final length = _controller.duration ?? Duration.zero;
    _controller.duration = length * stretch;
    try {
      await _controller.forward(from: 0).orCancel;
    } on TickerCanceled {
      // The screen closed during the motion: nothing is left to draw.
    } finally {
      if (!_disposed) _controller.duration = length;
      _appeared = [..._appeared, ..._appearing];
      _vanished = [..._vanished, ..._vanishing];
      _moved = [..._moved, ..._moving];
      _appearing = const [];
      _vanishing = const [];
      _combo = '';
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

/// The motions of [_player] over [_board], repainted on each of its ticks.
final class _MotionLayer extends CustomPainter {
  _MotionLayer(this._player, this._board, this._colorOf, this._labelOf)
    : super(repaint: _player);

  final BoardMotionPlayer _player;
  final BoardPainter _board;
  final Color Function(int fill) _colorOf;
  final String Function(int fill) _labelOf;

  @override
  void paint(Canvas canvas, Size size) =>
      _player.paintOn(canvas, _board, _colorOf, labelOf: _labelOf);

  @override
  bool shouldRepaint(_MotionLayer oldDelegate) =>
      oldDelegate._player != _player ||
      oldDelegate._board != _board ||
      oldDelegate._colorOf != _colorOf ||
      oldDelegate._labelOf != _labelOf;
}
