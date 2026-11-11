import '../../contracts/i_mergeable.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/events/i_domain_event.dart';
import '../../engine/outcome.dart';
import '../../engine/turn_template.dart';
import '../../engine/validation.dart';
import '../../geometry/hex_axis.dart';
import '../../geometry/hex_coord.dart';
import '../../geometry/i_coord.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_scoring_policy.dart';
import 'merge_tile.dart';
import 'merge_state.dart';
import 'slide_move.dart';
import 'tile_predicate.dart';
import 'tile_spawned.dart';
import 'tiles_merged.dart';

/// The rules of Hexa Merge: slide, merge equal tiles once per move, spawn a
/// tile, win on the target and lose when no slide changes the board.
///
/// Template Method pattern: a concrete step set for `TurnTemplate`, which
/// scores with the injected policy, so no points logic lives here. Strategy
/// pattern: a concrete `IGameRules`. The rules use only what the bound
/// `IMergeable<TTile>` promises, the bounded generic justified in the README's
/// Generic Engine section: tiles are never compared with `==`. The target is a
/// [TilePredicate], and a slide changes a line when a merge happens or a tile
/// ends at another position.
final class MergeRules<TTile extends IMergeable<TTile>>
    extends TurnTemplate<TTile, SlideMove, MergeState<TTile>> {
  /// How many tiles a game starts with.
  static const int startingTiles = 2;

  /// Creates the rules that end in victory when a tile satisfying [isTarget]
  /// appears, spawning from [_pieces] with [_random] and scoring with
  /// [scoring].
  MergeRules(
    this._pieces,
    IScoringPolicy<MergeState<TTile>> scoring,
    this._random, {
    required TilePredicate<TTile> isTarget,
  }) : _isTarget = isTarget,
       super(scoring);

  /// The rules of the assignment's game: the match is won when a tile's
  /// number reaches [target], 2048 unless a caller asks for another number.
  static MergeRules<MergeTile> standard(
    IPieceSource<MergeTile> pieces,
    IScoringPolicy<MergeState<MergeTile>> scoring,
    IRandomSource random, {
    int target = 2048,
  }) => MergeRules<MergeTile>(
    pieces,
    scoring,
    random,
    isTarget: (tile) => tile.value == target,
  );

  final TilePredicate<TTile> _isTarget;
  final IPieceSource<TTile> _pieces;

  /// The engine's generator: the engine restores it in place on undo and
  /// redo, so this reference stays valid.
  final IRandomSource _random;

  @override
  Validation validate(MergeState<TTile> state, SlideMove move) {
    final slide = _slide(state, move.direction);
    if (slide == null) {
      return const Validation.rejected('the direction is not one of the six');
    }
    if (!slide.changed) return const Validation.rejected('nothing moves');
    return const Validation.accepted();
  }

  @override
  void apply(
    MergeState<TTile> state,
    SlideMove move,
    List<IDomainEvent> events,
  ) {
    final slide = _slide(state, move.direction);
    if (slide == null) {
      throw ArgumentError.value(move, 'move', 'is not a unit direction');
    }
    for (final (coord, tile) in slide.cells) {
      if (tile == null) {
        state.board.remove(coord);
      } else {
        state.board.place(coord, tile);
      }
    }
    if (slide.produced.isNotEmpty) {
      events.add(TilesMerged<TTile>(slide.produced));
    }
  }

  @override
  void resolve(MergeState<TTile> state, List<IDomainEvent> events) {
    final empty = state.board.emptyCoords;
    if (empty.isEmpty) return;
    final tile = _pieces.next(_random);
    final at = empty[_random.nextInt(empty.length)];
    state.board.place(at, tile);
    events.add(TileSpawned<TTile>(at, tile));
  }

  @override
  Outcome evaluate(MergeState<TTile> state) {
    for (final coord in state.board.outline.cells) {
      final tile = state.board[coord];
      if (tile != null && _isTarget(tile)) return Outcome.won;
    }
    for (final direction in HexCoord.directions) {
      if (_slide(state, direction)!.changed) return Outcome.playing;
    }
    return Outcome.lost;
  }

  /// Slides every line toward [direction] without touching the board, or
  /// returns null when [direction] is not a unit direction. It holds no state
  /// between calls: on a board of 19 cells, recomputing is cheaper and simpler
  /// than remembering earlier boards.
  _Slide<TTile>? _slide(MergeState<TTile> state, HexCoord direction) {
    final negated = HexCoord.origin - direction;
    HexAxis? axis;
    for (final candidate in HexAxis.values) {
      if (candidate.step == direction || candidate.step == negated) {
        axis = candidate;
      }
    }
    if (axis == null) return null;
    // Lines come ordered along the axis step. Tiles pile up at the end of the
    // line when sliding along the step and at its start otherwise, so the line
    // is reversed in the first case to begin at the leading edge.
    final towardEnd = direction == axis.step;
    final cells = <(ICoord, TTile?)>[];
    final produced = <(ICoord, TTile)>[];
    var changed = false;
    final lines = state.board.axisLines([axis]);
    while (lines.hasNext()) {
      final walked = lines.next();
      final line = towardEnd ? walked.reversed.toList() : walked;
      // The tiles packed toward the leading edge, in order. The line changed
      // when a merge happens or when a tile is written to an index other
      // than the one it was read from; tiles are never compared with ==.
      final kept = <TTile>[];
      final mergedAt = <int>{};
      for (var read = 0; read < line.length; read++) {
        final (_, tile) = line[read];
        if (tile == null) continue;
        final last = kept.length - 1;
        if (last >= 0 &&
            !mergedAt.contains(last) &&
            kept[last].canMergeWith(tile)) {
          kept[last] = kept[last].mergeWith(tile);
          mergedAt.add(last);
          changed = true;
        } else {
          kept.add(tile);
          if (kept.length - 1 != read) changed = true;
        }
      }
      for (var i = 0; i < line.length; i++) {
        final (coord, _) = line[i];
        cells.add((coord, i < kept.length ? kept[i] : null));
        if (mergedAt.contains(i)) produced.add((coord, kept[i]));
      }
    }
    return _Slide<TTile>(cells, produced, changed);
  }
}

/// The result of sliding every line: the final content of each cell, the
/// tiles the merges produced and whether anything changed.
final class _Slide<TTile> {
  _Slide(this.cells, this.produced, this.changed);

  final List<(ICoord, TTile?)> cells;
  final List<(ICoord, TTile)> produced;
  final bool changed;
}
