import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/variants/lines/events/i_lines_event_visitor.dart';
import 'package:domain/variants/lines/events/lines_cleared.dart';
import 'package:domain/variants/lines/events/lines_piece_placed.dart';
import 'package:domain/variants/lines/events/tray_refilled.dart';

import '../appear_motion.dart';
import '../beat.dart';
import '../cell_fill.dart';
import '../cell_key.dart';
import '../i_beat_source.dart';
import '../no_motion.dart';
import '../sound_cue.dart';
import '../vanish_motion.dart';

/// Turns what each Lines move did into the steps the screen shows.
///
/// Observer pattern: an observer of the session's turn channel, which `main`
/// gives the use cases that create a match; it only keeps each event.
/// `MatchPresenter` then takes the steps ([takeBeats]); each names its cells by
/// their coordinates' keys, so it needs nothing else. Visitor pattern: the
/// events are read through [ILinesEventVisitor], so nothing asks an event its
/// class.
final class LinesChoreographer implements IObserver<ILinesEvent>, IBeatSource {
  /// A piece put on the board.
  static const place = SoundCue('place');

  /// One line cleared.
  static const clear = SoundCue('clear');

  /// More than one line cleared by one move.
  static const combo = SoundCue('combo');

  /// A new tray dealt.
  static const refill = SoundCue('refill');

  final List<ILinesEvent> _pending = [];

  @override
  void onEvent(ILinesEvent event) => _pending.add(event);

  @override
  List<Beat> takeBeats() {
    final beats = _LinesBeats();
    for (final event in _pending) {
      event.accept(beats);
    }
    _pending.clear();
    return beats.list;
  }
}

/// The steps of one move's Lines events, in the order they are visited.
final class _LinesBeats implements ILinesEventVisitor {
  final List<Beat> list = [];

  List<CellKey> _keysOf(List<ICoord> cells) => [
    for (final cell in cells) CellKey(cell),
  ];

  @override
  void visitPiecePlaced(LinesPiecePlaced event) => list.add(
    Beat(
      AppearMotion([
        for (final cell in _keysOf(event.cells))
          CellFill(cell, event.fill.index),
      ]),
      LinesChoreographer.place,
    ),
  );

  @override
  void visitCleared(LinesCleared event) => list.add(
    Beat(
      VanishMotion(_keysOf(event.cells), lines: event.lineCount),
      event.lineCount > 1 ? LinesChoreographer.combo : LinesChoreographer.clear,
    ),
  );

  @override
  void visitTrayRefilled(TrayRefilled event) =>
      list.add(const Beat(NoMotion(), LinesChoreographer.refill));
}
