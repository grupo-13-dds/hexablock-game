import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'package:domain/board/board.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/i_grid_geometry.dart';
import 'package:domain/shared/i_game_variant_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/merge_turn.dart';
import 'package:domain/variants/merge/slide_move.dart';

import 'i_saved_match_json_mapper.dart';

/// Hexa Merge's saved-match format: its state and its move as JSON.
///
/// Strategy pattern: a concrete strategy of [ISavedMatchJsonMapper]. A
/// state is its tiles (`[q, r, value]`), its generator's seed and step, its
/// score, the tiles its last turn merged, whether that turn made the
/// match's first target tile, and whether the match has made it (MRG-08).
/// A state saved before the target was recorded has neither, and reads as
/// one that has not made it, so a match kept across the update reopens
/// (MRG-13). Its tile source is the
/// factory's: Merge's holds no position of its own, every spawn comes from
/// the generator. The generator comes back as the one the factory makes,
/// moved to the saved step with `at`, so the mapper never names a concrete
/// generator and a reopened match spawns the same tiles. A move is the
/// index of its direction among the grid's directions; writing a move
/// whose direction is not one of them throws, so a save that could never
/// be read back fails when it is made, where it is logged.
final class MergeSavedMatchJsonMapper
    implements ISavedMatchJsonMapper<SlideMove, MergeState> {
  /// Creates the mapper that rebuilds states from [_factory]'s products on
  /// the grid of [_geometry].
  MergeSavedMatchJsonMapper(this._factory, this._geometry);

  final IGameVariantFactory<
    MergeTile,
    SlideMove,
    MergeTile,
    MergeState,
    IMergeEvent,
    UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
  >
  _factory;
  final IGridGeometry _geometry;

  @override
  int get version => 1;

  @override
  Map<String, Object?> stateToJson(MergeState state) => {
    'board': [
      for (final coord in state.board.outline.cells)
        if (!state.board.isEmpty(coord))
          [...coord.components, state.board.at(coord).value],
    ],
    'random': {'seed': state.random.seed, 'step': state.random.step},
    'score': state.score,
    'merged': [for (final tile in state.lastTurn.merged) tile.value],
    'madeTarget': state.lastTurn.madeTarget,
    'targetReached': state.targetReached,
  };

  @override
  MergeState stateFromJson(Map<String, Object?> json) => switch (json) {
    {
      'board': final List<Object?> tiles,
      'random': {'seed': final int seed, 'step': final int step},
      'score': final int score,
      'merged': final List<Object?> merged,
      'madeTarget': final bool madeTarget,
      'targetReached': final bool targetReached,
    } =>
      _state(
        tiles,
        seed: seed,
        step: step,
        score: score,
        lastTurn: MergeTurn([
          for (final value in merged) _tile(value),
        ], madeTarget),
        targetReached: targetReached,
      ),
    {
      'board': final List<Object?> tiles,
      'random': {'seed': final int seed, 'step': final int step},
      'score': final int score,
      'merged': final List<Object?> merged,
    }
        // Only a state saved before the target fields existed has neither;
        // one with a single or a broken target field is not a Merge state.
        when !json.containsKey('madeTarget') &&
            !json.containsKey('targetReached') =>
      _state(
        tiles,
        seed: seed,
        step: step,
        score: score,
        lastTurn: MergeTurn([for (final value in merged) _tile(value)]),
        targetReached: false,
      ),
    _ => throw FormatException('not a Merge state', json),
  };

  @override
  Map<String, Object?> moveToJson(SlideMove move) {
    final index = _geometry.directions.indexOf(move.direction);
    if (index < 0) {
      throw ArgumentError.value(
        move.direction,
        'move',
        'is not a direction of the grid',
      );
    }
    return {'direction': index};
  }

  @override
  SlideMove moveFromJson(Map<String, Object?> json) => switch (json) {
    {'direction': final int index}
        when index >= 0 && index < _geometry.directions.length =>
      SlideMove(_geometry.directions[index]),
    _ => throw FormatException('not a Merge move', json),
  };

  /// A state with the saved tiles and generator, its numbers at zero.
  MergeState _state(
    List<Object?> tiles, {
    required int seed,
    required int step,
    required int score,
    required MergeTurn lastTurn,
    required bool targetReached,
  }) {
    final fresh = _factory.createInitialState(
      _factory.createBoardBuilder().build(),
      _factory.createPieceSource(),
      seed,
    );
    return MergeState(
      board: _board(tiles),
      pieces: fresh.pieces,
      random: fresh.random.at(seed: seed, step: step),
      score: score,
      lastTurn: lastTurn,
      targetReached: targetReached,
    );
  }

  /// The factory's empty board with the saved tiles placed on it.
  Board<MergeTile> _board(List<Object?> tiles) {
    final board = _factory.createBoardBuilder().build();
    for (final tile in tiles) {
      switch (tile) {
        case [final int q, final int r, final int value]:
          final coord = _geometry.cellAt(q, r);
          if (!board.contains(coord)) {
            throw FormatException('a saved tile is off the board', tile);
          }
          board.place(coord, _tile(value));
        default:
          throw FormatException('a tile must be [q, r, value]', tile);
      }
    }
    return board;
  }

  MergeTile _tile(Object? json) => switch (json) {
    final int value => MergeTile(value),
    _ => throw FormatException('a tile value must be a whole number', json),
  };
}
