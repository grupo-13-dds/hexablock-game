import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'package:domain/variants/merge/events/i_merge_event_visitor.dart';
import 'package:domain/variants/merge/events/target_reached.dart';
import 'package:domain/variants/merge/events/tile_spawned.dart';
import 'package:domain/variants/merge/events/tiles_merged.dart';
import 'package:domain/variants/merge/events/tiles_slid.dart';

import '../appear_motion.dart';
import '../beat.dart';
import '../celebrate_motion.dart';
import '../cell_fill.dart';
import '../cell_key.dart';
import '../cell_transfer.dart';
import '../i_beat_source.dart';
import '../move_motion.dart';
import '../sound_cue.dart';

/// Turns what each Merge move did into the steps the screen shows.
///
/// Observer pattern: an observer of the session's turn channel, which
/// `main` gives the use cases that create a match; it only keeps each
/// event. `MatchPresenter` then takes the steps ([takeBeats]); each names
/// its cells by their coordinates' keys, so it needs nothing else. Visitor
/// pattern: the events are read through [IMergeEventVisitor], so nothing
/// asks an event its class.
final class MergeChoreographer implements IObserver<IMergeEvent>, IBeatSource {
  /// Tiles sliding.
  static const slide = SoundCue('slide');

  /// Equal tiles merged.
  static const merge = SoundCue('merge');

  /// A new tile.
  static const spawn = SoundCue('spawn');

  final List<IMergeEvent> _pending = [];

  @override
  void onEvent(IMergeEvent event) => _pending.add(event);

  @override
  List<Beat> takeBeats() {
    final beats = _MergeBeats();
    for (final event in _pending) {
      event.accept(beats);
    }
    _pending.clear();
    return beats.list;
  }
}

/// The steps of one move's Merge events, in the order they are visited.
final class _MergeBeats implements IMergeEventVisitor {
  final List<Beat> list = [];

  @override
  void visitSlid(TilesSlid event) => list.add(
    Beat(
      MoveMotion([
        for (final move in event.moves.entries)
          CellTransfer(CellKey(move.key), CellKey(move.value)),
      ]),
      MergeChoreographer.slide,
    ),
  );

  @override
  void visitMerged(TilesMerged event) => list.add(
    Beat(
      AppearMotion([
        for (final merged in event.cells.entries)
          CellFill(CellKey(merged.key), merged.value.value),
      ]),
      MergeChoreographer.merge,
    ),
  );

  @override
  void visitSpawned(TileSpawned event) => list.add(
    Beat(
      AppearMotion([CellFill(CellKey(event.at), event.tile.value)]),
      MergeChoreographer.spawn,
    ),
  );

  /// The target tile is celebrated over its cell, and the match is won
  /// (MRG-08). The celebration is silent: `MatchSoundObserver` plays the
  /// victory once, for the `MatchWon` that comes with it.
  @override
  void visitTargetReached(TargetReached event) => list.add(
    Beat(
      CelebrateMotion(CellKey(event.at), '${event.tile.value}!'),
      SoundCue.silence,
    ),
  );
}
