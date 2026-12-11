import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/fit_piece_placed.dart';
import 'package:domain/variants/fit/events/fit_slot_refilled.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:domain/variants/fit/events/i_fit_event_visitor.dart';

import '../appear_motion.dart';
import '../beat.dart';
import '../cell_fill.dart';
import '../cell_key.dart';
import '../i_beat_source.dart';
import '../no_motion.dart';
import '../sound_cue.dart';

/// Turns what each Fit move did into the steps the screen shows.
///
/// Observer pattern: an observer of the session's turn channel, which
/// `main` gives the use cases that create a match; it only keeps each
/// event. `MatchPresenter` then takes the steps ([takeBeats]); each names
/// its cells by their coordinates' keys and the placed piece by the
/// event's own fill, so it needs nothing else. Visitor pattern: the
/// events are read through [IFitEventVisitor], so nothing asks an event
/// its class.
final class FitChoreographer implements IObserver<IFitEvent>, IBeatSource {
  /// A piece put on the figure.
  static const place = SoundCue('place');

  /// A new piece dealt to a slot.
  static const refill = SoundCue('refill');

  final List<IFitEvent> _pending = [];

  @override
  void onEvent(IFitEvent event) => _pending.add(event);

  @override
  List<Beat> takeBeats() {
    final beats = _FitBeats();
    for (final event in _pending) {
      event.accept(beats);
    }
    _pending.clear();
    return beats.list;
  }
}

/// The steps of one move's Fit events, in the order they are visited.
final class _FitBeats implements IFitEventVisitor {
  final List<Beat> list = [];

  @override
  void visitPiecePlaced(FitPiecePlaced event) => list.add(
    Beat(
      AppearMotion([
        for (final cell in event.cells)
          CellFill(CellKey(cell), event.piece.value),
      ]),
      FitChoreographer.place,
    ),
  );

  @override
  void visitSlotRefilled(FitSlotRefilled event) =>
      list.add(const Beat(NoMotion(), FitChoreographer.refill));
}
