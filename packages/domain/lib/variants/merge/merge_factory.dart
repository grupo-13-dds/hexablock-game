import 'events/i_merge_event.dart';
import '../../board/board.dart';
import '../../board/i_board_builder.dart';
import '../../board/radial_board_builder.dart';
import '../../capabilities/i_move_counted.dart';
import '../../capabilities/i_timed.dart';
import '../../engine/seeded_random.dart';
import '../../engine/commands/command_history.dart';
import '../../engine/i_game_engine.dart';
import '../../engine/i_match_timer.dart';
import '../../engine/i_move_counter.dart';
import '../../engine/states/i_match_state.dart';
import '../../engine/undoable_game_session.dart';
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
/// builder, piece source (Strategy), scoring policy, rules, session and
/// progress model of the variant, and assembles the initial state from
/// them.
final class MergeFactory
    implements
        IGameVariantFactory<
          MergeTile,
          SlideMove,
          MergeTile,
          MergeState,
          IMergeEvent,
          UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
        > {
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
  IGameRules<MergeTile, SlideMove, MergeState, IMergeEvent> createRules(
    IScoringPolicy<MergeState> scoring,
    IMoveCounted moves,
    ITimed time,
  ) => MergeRules(scoring, geometry.directions);

  /// [board] with its starting tiles, which the state draws from [pieces]
  /// and places with a `SeededRandom` seeded with [seed] (MRG-11); the state
  /// keeps [pieces] and the generator for the later spawns.
  @override
  MergeState createInitialState(
    Board<MergeTile> board,
    IPieceSource<MergeTile> pieces,
    int seed,
  ) => MergeState.initial(
    board: board,
    pieces: pieces,
    random: SeededRandom(seed),
    startingTiles: MergeRules.startingTiles,
  );

  /// A session with undo, whose new history keeps one move, with its redo
  /// (MRG-10).
  @override
  UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
  createSession(
    IGameEngine<MergeTile, SlideMove, MergeState, IMergeEvent> engine,
    IMatchState<MergeTile, SlideMove, MergeState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
  }) => UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>(
    engine,
    initial,
    moveCounter: moveCounter,
    timer: timer,
    history: CommandHistory.limited(1),
  );

  @override
  IProgressModel createProgressModel() => const HighScoreProgress();
}
