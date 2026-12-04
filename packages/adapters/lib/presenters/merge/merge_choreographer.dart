import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'package:domain/variants/merge/events/i_merge_event_visitor.dart';
import 'package:domain/variants/merge/events/tile_spawned.dart';
import 'package:domain/variants/merge/events/tiles_merged.dart';
import 'package:domain/variants/merge/events/tiles_slid.dart';
import 'package:domain/variants/merge/merge_state.dart';

import '../appear_motion.dart';
import '../beat.dart';
import '../cell_fill.dart';
import '../cell_transfer.dart';
import '../i_beat_source.dart';
import '../move_motion.dart';
import '../pulse_motion.dart';
import '../sound_cue.dart';

/// Turns what each Merge move did into the steps the screen shows.
///
/// Observer pattern: an observer of the session's turn channel, which
/// `main` gives the use cases that create a match; it only keeps each
/// event. `MatchPresenter` then takes the steps ([takeBeats]) with the
/// board after the move. Visitor pattern: the events are read through
/// [IMergeEventVisitor], so nothing asks an event its class.
final class MergeChoreographer
    implements IObserver<IMergeEvent>, IBeatSource<MergeState> {
  final List<IMergeEvent> _pending = [];

  @override
  void onEvent(IMergeEvent event) => _pending.add(event);

  @override
  List<Beat> takeBeats(MergeState after) {
    final beats = _MergeBeats(after.board.outline.cells.toList());
    for (final event in _pending) {
      event.accept(beats);
    }
    _pending.clear();
    return beats.list;
  }
}

/// The steps of one move's Merge events, in the order they are visited.
final class _MergeBeats implements IMergeEventVisitor {
  _MergeBeats(this._cells);

  /// The board's cells, in the order of the view model's cells.
  final List<ICoord> _cells;

  final List<Beat> list = [];

  @override
  void visitSlid(TilesSlid event) => list.add(
    Beat(
      MoveMotion([
        for (final move in event.moves.entries)
          CellTransfer(_cells.indexOf(move.key), _cells.indexOf(move.value)),
      ]),
      SoundCue.slide,
    ),
  );

  @override
  void visitMerged(TilesMerged event) => list.add(
    Beat(
      PulseMotion([for (final cell in event.cells.keys) _cells.indexOf(cell)]),
      SoundCue.merge,
    ),
  );

  @override
  void visitSpawned(TileSpawned event) => list.add(
    Beat(
      AppearMotion([CellFill(_cells.indexOf(event.at), event.tile.value)]),
      SoundCue.spawn,
    ),
  );
}
