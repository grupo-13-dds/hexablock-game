import '../../board/i_board_builder.dart';
import '../../board/standard_board_builder.dart';
import '../../capabilities/i_move_counted.dart';
import '../../capabilities/i_timed.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/commands/command_history.dart';
import '../../engine/commands/move_command.dart';
import '../../engine/i_game_rules.dart';
import '../../shared/game_id.dart';
import '../../shared/high_score_progress.dart';
import '../../shared/i_game_variant_factory.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_progress_model.dart';
import '../../shared/i_scoring_policy.dart';
import '../../shared/seeded_random.dart';
import 'merge_rules.dart';
import 'merge_scoring.dart';
import 'merge_state.dart';
import 'merge_tile.dart';
import 'merge_tile_source.dart';
import 'slide_move.dart';

/// Builds the family of objects that make up one Hexa Merge game.
///
/// Abstract Factory pattern: a concrete factory. It only produces the board
/// builder, piece source (Strategy), scoring policy, rules and progress model
/// of the variant, and assembles the initial state from them.
final class MergeFactory
    implements
        IGameVariantFactory<
          MergeTile,
          SlideMove,
          MergeTile,
          MergeState<MergeTile>
        > {
  /// Creates the factory of Hexa Merge.
  const MergeFactory();

  /// The board radius of the assignment: 2 gives 19 cells.
  static const int _radius = 2;

  @override
  GameId get gameId => const GameId('merge');

  @override
  IBoardBuilder<MergeTile> createBoardBuilder() => _boardBuilder();

  @override
  IPieceSource<MergeTile> createPieceSource() => MergeTileSource();

  /// [MergeScoring], with no decorators. Merge needs neither [moves] nor
  /// [time].
  @override
  IScoringPolicy<MergeState<MergeTile>> createScoringPolicy(
    IMoveCounted moves,
    ITimed time,
  ) => MergeScoring<MergeTile>((tile) => tile.value);

  /// The rules, scoring with [scoring]. Merge ignores [moves] and [time], and
  /// does not draw from [random] yet: its generator still lives in the state.
  @override
  IGameRules<MergeTile, SlideMove, MergeState<MergeTile>> createRules(
    IScoringPolicy<MergeState<MergeTile>> scoring,
    IMoveCounted moves,
    ITimed time,
    IRandomSource random,
  ) => MergeRules.standard(createPieceSource(), scoring);

  @override
  MergeState<MergeTile> createInitialState(int seed) {
    final random = SeededRandom(seed);
    final source = createPieceSource();
    final board = _boardBuilder()
        .scatter(MergeRules.startingTiles, () => source.next(random), random)
        .build();
    return MergeState<MergeTile>(board: board, random: random);
  }

  @override
  CommandHistory<MoveCommand<MergeTile, SlideMove, MergeState<MergeTile>>>?
  createHistory() => CommandHistory(maxDepth: 1);

  @override
  IProgressModel createProgressModel() => const HighScoreProgress();

  /// The concrete builder, because the random start needs its `scatter`.
  StandardBoardBuilder<MergeTile> _boardBuilder() =>
      StandardBoardBuilder<MergeTile>(radius: _radius);
}
