import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/variants/lines/events/i_lines_event_visitor.dart';
import 'package:domain/variants/lines/events/lines_cleared.dart';
import 'package:domain/variants/lines/events/lines_piece_placed.dart';
import 'package:domain/variants/lines/events/tray_refilled.dart';
import 'package:domain/variants/lines/lines_state.dart';

import '../appear_motion.dart';
import '../beat.dart';
import '../cell_fill.dart';
import '../i_beat_source.dart';
import '../no_motion.dart';
import '../sound_cue.dart';
import '../vanish_motion.dart';

/// Turns what each Lines move did into the steps the screen shows.
///
/// Observer pattern: an observer of the session's turn channel, which
/// `main` gives the use cases that create a match; it only keeps each
/// event. `MatchPresenter` then takes the steps ([takeBeats]) with the
/// board after the move. Visitor pattern: the events are read through
/// [ILinesEventVisitor], so nothing asks an event its class.
final class LinesChoreographer
    implements IObserver<ILinesEvent>, IBeatSource<LinesState> {
  final List<ILinesEvent> _pending = [];

  @override
  void onEvent(ILinesEvent event) => _pending.add(event);

  @override
  List<Beat> takeBeats(LinesState after) {
    final beats = _LinesBeats(after.board.outline.cells.toList());
    for (final event in _pending) {
      event.accept(beats);
    }
    _pending.clear();
    return beats.list;
  }
}

/// The steps of one move's Lines events, in the order they are visited.
final class _LinesBeats implements ILinesEventVisitor {
  _LinesBeats(this._cells);

  /// The board's cells, in the order of the view model's cells.
  final List<ICoord> _cells;

  final List<Beat> list = [];

  List<int> _indexesOf(List<ICoord> cells) => [
    for (final cell in cells) _cells.indexOf(cell),
  ];

  @override
  void visitPiecePlaced(LinesPiecePlaced event) => list.add(
    Beat(
      AppearMotion([
        for (final cell in _indexesOf(event.cells))
          CellFill(cell, event.fill.index),
      ]),
      SoundCue.place,
    ),
  );

  @override
  void visitCleared(LinesCleared event) => list.add(
    Beat(
      VanishMotion(_indexesOf(event.cells)),
      event.lineCount > 1 ? SoundCue.combo : SoundCue.clear,
    ),
  );

  @override
  void visitTrayRefilled(TrayRefilled event) =>
      list.add(const Beat(NoMotion(), SoundCue.refill));
}
