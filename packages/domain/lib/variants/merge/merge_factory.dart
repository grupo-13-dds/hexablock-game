import '../../board/i_board_builder.dart';
import '../../board/radial_board_builder.dart';
import '../../capabilities/i_move_counted.dart';
import '../../capabilities/i_timed.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/commands/command_history.dart';
import '../../engine/commands/i_command_history.dart';
import '../../engine/i_game_rules.dart';
import '../../geometry/i_grid_geometry.dart';
import '../../shared/game_id.dart';
import '../../shared/high_score_progress.dart';
import '../../shared/i_game_variant_factory.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_progress_model.dart';
import '../../shared/i_scoring_policy.dart';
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
        IGameVariantFactory<MergeTile, SlideMove, MergeTile, MergeState> {
  /// Creates the factory of Hexa Merge on the grid [geometry] describes.
  const MergeFactory(this.geometry);

  /// The grid the board and the slide directions are built on.
  final IGridGeometry geometry;

  /// The board radius of the assignment: 2 gives 19 cells.
  static const int _radius = 2;

  @override
  GameId get gameId => const GameId('merge');

  @override
  IBoardBuilder<MergeTile> createBoardBuilder() =>
      RadialBoardBuilder<MergeTile>(geometry, radius: _radius);

  @override
  IPieceSource<MergeTile> createPieceSource() => MergeTileSource();

  /// [MergeScoring], with no decorators. Merge needs neither [moves] nor
  /// [time].
  @override
  IScoringPolicy<MergeState> createScoringPolicy(
    IMoveCounted moves,
    ITimed time,
  ) => const MergeScoring();

  /// The rules, scoring with [scoring]. Merge ignores [moves] and [time].
  @override
  IGameRules<MergeTile, SlideMove, MergeState> createRules(
    IScoringPolicy<MergeState> scoring,
    IMoveCounted moves,
    ITimed time,
  ) => MergeRules(scoring, geometry.directions);

  /// The board with its starting tiles, which the state draws and places
  /// with [random]; the state keeps the tile source and [random] for the
  /// later spawns.
  @override
  MergeState createInitialState(IRandomSource random) => MergeState.initial(
    board: createBoardBuilder().build(),
    pieces: createPieceSource(),
    random: random,
    startingTiles: MergeRules.startingTiles,
  );

  /// One move of undo, with its redo (MRG-10).
  @override
  ICommandHistory createHistory() => CommandHistory.limited(1);

  @override
  IProgressModel createProgressModel() => const HighScoreProgress();
}
