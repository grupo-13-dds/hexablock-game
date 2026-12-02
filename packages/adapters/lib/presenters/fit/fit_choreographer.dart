import 'package:domain/board/board.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/fit_piece_placed.dart';
import 'package:domain/variants/fit/events/fit_slot_refilled.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:domain/variants/fit/events/i_fit_event_visitor.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';

import '../appear_motion.dart';
import '../beat.dart';
import '../cell_fill.dart';
import '../i_beat_source.dart';
import '../no_motion.dart';
import '../sound_cue.dart';

/// Turns what each Fit move did into the steps the screen shows.
///
/// Observer pattern: an observer of the session's turn channel, which
/// `main` gives the use cases that create a match; it only keeps each
/// event. `MatchPresenter` then takes the steps ([takeBeats]) with the
/// board after the move: each level has its own figure, and a placed piece
/// stays on it, so the board tells the piece's fill. Visitor pattern: the
/// events are read through [IFitEventVisitor], so nothing asks an event
/// its class.
final class FitChoreographer
    implements IObserver<IFitEvent>, IBeatSource<FitState> {
  final List<IFitEvent> _pending = [];

  @override
  void onEvent(IFitEvent event) => _pending.add(event);

  @override
  List<Beat> takeBeats(FitState after) {
    final beats = _FitBeats(after.board);
    for (final event in _pending) {
      event.accept(beats);
    }
    _pending.clear();
    return beats.list;
  }
}

/// The steps of one move's Fit events, in the order they are visited.
final class _FitBeats implements IFitEventVisitor {
  _FitBeats(this._board);

  /// The board after the move.
  final Board<PieceId> _board;

  final List<Beat> list = [];

  @override
  void visitPiecePlaced(FitPiecePlaced event) {
    final cells = _board.outline.cells.toList();
    list.add(
      Beat(
        AppearMotion([
          for (final cell in event.cells)
            CellFill(cells.indexOf(cell), _board.at(cell).value),
        ]),
        SoundCue.place,
      ),
    );
  }

  @override
  void visitSlotRefilled(FitSlotRefilled event) =>
      list.add(const Beat(NoMotion(), SoundCue.refill));
}
