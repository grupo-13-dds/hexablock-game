import '../../contracts/i_mergeable.dart';
import '../../engine/events/i_domain_event.dart';
import '../../engine/outcome.dart';
import '../../engine/turn_template.dart';
import '../../engine/validation.dart';
import '../../geometry/hex_axis.dart';
import '../../geometry/hex_coord.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_scoring_policy.dart';
import 'merge_tile.dart';
import 'merge_state.dart';
import 'slide_move.dart';
import 'tile_spawned.dart';
import 'tiles_merged.dart';

/// The rules of Hexa Merge: slide, merge equal tiles once per move, spawn a
/// tile, win on the target and lose when no slide changes the board.
///
/// Template Method pattern: a concrete step set for `TurnTemplate`. Strategy
/// pattern: a concrete `IGameRules`. The merge is written only against
/// `IMergeable<TTile>`, the bounded generic justified in the README's
/// Generic Engine section.
final class MergeRules<TTile extends IMergeable<TTile>>
    extends TurnTemplate<TTile, SlideMove, MergeState<TTile>> {
  /// How many tiles a game starts with.
  // TENTATIVE (Q-5): team to confirm
  static const int startingTiles = 2;

  /// Creates the rules that end in victory when a [target] tile appears,
  /// spawning from [_pieces] and scoring with [_scoring].
  MergeRules(this._pieces, this._scoring, {required TTile target})
    : _target = target;

  /// The rules of the assignment's game: the target is the 2048 tile unless
  /// [target] says otherwise.
  static MergeRules<MergeTile> standard(
    IPieceSource<MergeTile> pieces,
    IScoringPolicy<MergeState<MergeTile>> scoring, {
    MergeTile? target,
  }) =>
      MergeRules<MergeTile>(pieces, scoring, target: target ?? MergeTile(2048));

  final TTile _target;
  final IPieceSource<TTile> _pieces;
  final IScoringPolicy<MergeState<TTile>> _scoring;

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
    final tile = _pieces.next(state.random);
    final at = empty[state.random.nextInt(empty.length)];
    state.board.place(at, tile);
    events.add(TileSpawned<TTile>(at, tile));
  }

  @override
  int score(
    MergeState<TTile> before,
    MergeState<TTile> after,
    List<IDomainEvent> events,
  ) => _scoring.pointsFor(before, after, events);

  @override
  Outcome evaluate(MergeState<TTile> state) {
    for (final coord in state.board.outline.cells) {
      if (state.board[coord] == _target) return Outcome.won;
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
    for (final candidate in HexAxis.standard) {
      if (candidate.step == direction || candidate.step == negated) {
        axis = candidate;
      }
    }
    if (axis == null) return null;
    // Lines come ordered along the axis step. Tiles pile up at the end of the
    // line when sliding along the step and at its start otherwise, so the line
    // is reversed in the first case to begin at the leading edge.
    final towardEnd = direction == axis.step;
    final cells = <(HexCoord, TTile?)>[];
    final produced = <(HexCoord, TTile)>[];
    var changed = false;
    final lines = state.board.axisLines([axis]);
    while (lines.moveNext()) {
      final line = towardEnd ? lines.current.reversed.toList() : lines.current;
      final tiles = <TTile>[];
      final mergedAt = <int>{};
      for (final (_, tile) in line) {
        if (tile == null) continue;
        final last = tiles.isEmpty ? null : tiles.last;
        if (last != null &&
            !mergedAt.contains(tiles.length - 1) &&
            last.canMergeWith(tile)) {
          tiles[tiles.length - 1] = last.mergeWith(tile);
          mergedAt.add(tiles.length - 1);
        } else {
          tiles.add(tile);
        }
      }
      for (var i = 0; i < line.length; i++) {
        final (coord, before) = line[i];
        final after = i < tiles.length ? tiles[i] : null;
        if (after != before) changed = true;
        cells.add((coord, after));
        if (mergedAt.contains(i)) produced.add((coord, tiles[i]));
      }
    }
    return _Slide<TTile>(cells, produced, changed);
  }
}

/// The result of sliding every line: the final content of each cell, the
/// tiles the merges produced and whether anything changed.
final class _Slide<TTile> {
  _Slide(this.cells, this.produced, this.changed);

  final List<(HexCoord, TTile?)> cells;
  final List<(HexCoord, TTile)> produced;
  final bool changed;
}
