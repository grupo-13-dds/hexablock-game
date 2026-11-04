import '../../board/i_board_builder.dart';
import '../../board/shape_board_builder.dart';
import '../../engine/commands/command_history.dart';
import '../../engine/i_game_rules.dart';
import '../../geometry/shape_outlines.dart';
import '../../shared/game_id.dart';
import '../../shared/high_score_progress.dart';
import '../../shared/i_game_variant_factory.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_progress_model.dart';
import '../../shared/i_scoring_policy.dart';
import '../../shared/seeded_random.dart';
import '../../shared/weighted_piece_source.dart';
import 'merge_config.dart';
import 'merge_rules.dart';
import 'merge_scoring.dart';
import 'merge_state.dart';
import 'merge_tile.dart';
import 'slide_move.dart';

/// Builds the family of objects that make up one Hexa Merge game.
///
/// Abstract Factory pattern: a concrete factory. It picks the variant's piece
/// source, scoring policy (Strategy), rules and progress model, and hands out
/// a board builder (Builder pattern).
final class MergeFactory
    implements
        IGameVariantFactory<
          MergeTile,
          SlideMove,
          MergeTile,
          MergeState<MergeTile>
        > {
  /// Creates the factory; [config] defaults to the assignment's game.
  MergeFactory([MergeConfig<MergeTile>? config])
    : _config = config ?? MergeConfig.standard();

  final MergeConfig<MergeTile> _config;

  @override
  GameId get gameId => const GameId('merge');

  @override
  IBoardBuilder<MergeTile> createBoardBuilder() =>
      ShapeBoardBuilder<MergeTile>().withShape(
        ShapeOutlines.hexagon(_config.radius),
      );

  @override
  IPieceSource<MergeTile> createPieceSource() =>
      WeightedPieceSource<MergeTile>(_config.spawnWeights);

  @override
  IScoringPolicy<MergeState<MergeTile>> createScoringPolicy() =>
      MergeScoring<MergeTile>((tile) => tile.value);

  @override
  IGameRules<MergeTile, SlideMove, MergeState<MergeTile>> createRules() =>
      MergeRules<MergeTile>(
        _config,
        createPieceSource(),
        createScoringPolicy(),
      );

  @override
  MergeState<MergeTile> createInitialState(int seed) {
    final board = createBoardBuilder().build();
    final random = SeededRandom(seed);
    final pieces = createPieceSource();
    for (var i = 0; i < _config.initialTiles; i++) {
      final empty = board.emptyCoords;
      if (empty.isEmpty) break;
      final tile = pieces.next(random);
      board.place(empty[random.nextInt(empty.length)], tile);
    }
    return MergeState<MergeTile>(board: board, random: random);
  }

  @override
  CommandHistory? createHistory() => CommandHistory(maxDepth: 1);

  @override
  IProgressModel createProgressModel() => const HighScoreProgress();
}
