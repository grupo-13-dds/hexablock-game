import '../../board/board.dart';
import '../../engine/i_outcome.dart';
import '../../engine/lost.dart';
import '../../engine/still_playing.dart';
import '../../engine/turn_template.dart';
import '../../engine/action_result.dart';
import '../../geometry/i_coord.dart';
import '../../geometry/i_direction.dart';
import 'merge_tile.dart';
import 'merge_state.dart';
import 'slide_move.dart';
import 'events/i_merge_event.dart';
import 'events/target_reached.dart';
import 'events/tile_spawned.dart';
import 'events/tiles_merged.dart';
import 'events/tiles_slid.dart';

/// The rules of Hexa Merge: slide, merge equal tiles once per move, spawn a
/// tile, announce the target tile and go on, and lose when no slide changes
/// the board. The game is endless (MRG-08).
///
/// Template Method pattern: a concrete step set for `TurnTemplate`, which
/// scores with the injected policy, so no points logic lives here. Strategy
/// pattern: a concrete `IGameRules`. Tiles merge through what `MergeTile`
/// promises as an `IMergeable` (`canMergeWith`, `mergeWith`), and a slide
/// changes a line when a merge happens or a tile ends at another position.
final class MergeRules
    extends TurnTemplate<MergeTile, SlideMove, MergeState, IMergeEvent> {
  /// How many tiles a game starts with.
  static const int startingTiles = 2;

  /// Creates the rules, scoring with `scoring`. A merge that makes a tile
  /// of [_target], 2048 unless a caller asks for another number, is
  /// announced as `TargetReached`, and the match goes on (MRG-08).
  /// [_directions] are the directions of the board's grid: the match is
  /// lost when a slide in none of them changes the board. The tiles spawn
  /// from the state's own source and generator.
  MergeRules(super.scoring, this._directions, {int target = 2048})
    : _target = target;

  final int _target;
  final List<IDirection> _directions;

  @override
  ActionResult validate(MergeState state, SlideMove move) {
    // The slide is tried on a copy of the board alone: only whether it
    // changes anything matters, so the tile source and the generator are
    // not copied.
    if (!_slideOn(state.board.clone(), move.direction, {}, {})) {
      return const ActionResult.rejected('nothing moves');
    }
    return const ActionResult.accepted();
  }

  @override
  void apply(MergeState state, SlideMove move, List<IMergeEvent> events) {
    final merged = <ICoord, MergeTile>{};
    final moves = <ICoord, ICoord>{};
    _slideOn(state.board, move.direction, merged, moves);
    state.slid(merged.values.toList());
    events.add(TilesSlid(moves));
    if (merged.isNotEmpty) events.add(TilesMerged(merged));
    // The target is a milestone: the game goes on (MRG-08).
    for (final made in merged.entries) {
      if (made.value.value == _target) {
        events.add(TargetReached(made.key, made.value));
      }
    }
  }

  /// Spawns one tile from the state's source on an empty cell the state's
  /// generator picks: the tile first, then its cell (MRG-05, MRG-11).
  @override
  void replenish(MergeState state, List<IMergeEvent> events) {
    final empty = state.board.emptyCoords;
    if (empty.isEmpty) return;
    final tile = state.pieces.next(state.random);
    final at = empty[state.random.nextInt(empty.length)];
    state.board.place(at, tile);
    events.add(TileSpawned(at, tile));
  }

  /// The game is endless: it goes on while a slide changes the board, and
  /// is lost once none does (MRG-08, MRG-09). It is never won.
  @override
  IOutcome evaluate(MergeState state) {
    for (final direction in _directions) {
      if (_slideOn(state.board.clone(), direction, {}, {})) {
        return const StillPlaying();
      }
    }
    return const Lost();
  }

  /// Slides every tile of [board] toward [direction], adds to [merged] each
  /// merged tile under its position and to [moves] each tile that moved,
  /// from the cell it left to the cell it reached, and returns whether
  /// anything moved or merged. To ask only whether a slide would change the board, a caller
  /// passes a copy of the board (`state.board.clone()`), not of the whole
  /// state.
  bool _slideOn(
    Board<MergeTile> board,
    IDirection direction,
    Map<ICoord, MergeTile> merged,
    Map<ICoord, ICoord> moves,
  ) {
    var changed = false;
    final lines = board.axisLines([direction.axis]);
    while (lines.hasNext()) {
      // Lines come ordered along the axis step. Tiles pile up at the end of
      // the line when sliding along the step and at its start otherwise, so
      // the line is reversed in the first case to begin at the leading edge.
      final walked = lines.next();
      final line = direction.alongStep ? walked.reversed.toList() : walked;
      // The tiles packed toward the leading edge, in order. The line changed
      // when a merge happens or when a tile is written to an index other
      // than the one it was read from; tiles are never compared with ==.
      final kept = <MergeTile>[];
      final mergedAt = <int>{};
      // The index each kept tile was read from, in the order of kept.
      final readFrom = <int>[];
      for (var read = 0; read < line.length; read++) {
        if (board.isEmpty(line[read])) continue;
        final tile = board.at(line[read]);
        final last = kept.length - 1;
        if (last >= 0 &&
            !mergedAt.contains(last) &&
            kept[last].canMergeWith(tile)) {
          kept[last] = kept[last].mergeWith(tile);
          mergedAt.add(last);
          moves[line[read]] = line[last];
          changed = true;
        } else {
          kept.add(tile);
          readFrom.add(read);
          if (kept.length - 1 != read) changed = true;
        }
      }
      for (var i = 0; i < line.length; i++) {
        if (i < kept.length) {
          board.place(line[i], kept[i]);
          final from = readFrom[i];
          if (from != i) moves[line[from]] = line[i];
        } else {
          board.remove(line[i]);
        }
        if (mergedAt.contains(i)) merged[line[i]] = kept[i];
      }
    }
    return changed;
  }
}
