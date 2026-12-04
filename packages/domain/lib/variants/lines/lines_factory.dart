import '../../board/board.dart';
import '../../geometry/i_grid_geometry.dart';
import '../../board/i_board_builder.dart';
import '../../board/radial_board_builder.dart';
import '../../capabilities/i_move_counted.dart';
import '../../capabilities/i_timed.dart';
import '../../engine/seeded_random.dart';
import '../../engine/game_session.dart';
import '../../engine/i_game_engine.dart';
import '../../engine/i_match_timer.dart';
import '../../engine/i_move_counter.dart';
import '../../engine/states/i_match_state.dart';
import '../../engine/decorators/bonus_multiplier_scoring.dart';
import '../../engine/i_game_rules.dart';
import '../../shared/game_id.dart';
import '../../shared/high_score_progress.dart';
import '../../shared/i_game_variant_factory.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_progress_model.dart';
import '../../shared/i_scoring_policy.dart';
import '../../shared/piece.dart';
import 'piece_color.dart';
import 'lines_piece_source.dart';
import 'lines_rules.dart';
import 'lines_scoring.dart';
import 'lines_state.dart';
import 'place_piece.dart';
import 'events/i_lines_event.dart';

/// Produces every part of a Hexa Lines game: board builder, piece source,
/// scoring policy, rules, initial state, session and progress model.
///
/// Abstract Factory pattern: the concrete factory of the Lines family.
/// Decorator pattern: wraps the scoring policy in the streak multiplier.
final class LinesFactory
    implements
        IGameVariantFactory<
          PieceColor,
          PlacePiece,
          Piece<PieceColor>,
          LinesState,
          ILinesEvent,
          GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
        > {
  /// Creates the factory of Hexa Lines on the grid [geometry] describes.
  const LinesFactory(this.geometry);

  /// The grid the board, the pieces and the lines are built on.
  final IGridGeometry geometry;

  /// The board radius of the assignment: 4 gives 61 cells.
  static const int _radius = 4;

  @override
  GameId get gameId => const GameId('lines');

  @override
  IBoardBuilder<PieceColor> createBoardBuilder() =>
      RadialBoardBuilder<PieceColor>(geometry, radius: _radius);

  @override
  IPieceSource<Piece<PieceColor>> createPieceSource() =>
      LinesPieceSource(geometry);

  /// [LinesScoring], doubled from the second clearing turn in a row
  /// (LIN-08). The streak lives in the state, so the policy keeps nothing
  /// between turns. Lines needs neither [moves] nor [time].
  @override
  IScoringPolicy<LinesState> createScoringPolicy(
    IMoveCounted moves,
    ITimed time,
  ) => BonusMultiplierScoring<LinesState>(
    const LinesScoring(),
    factor: LinesScoring.streakFactor,
    when: LinesScoring.streakApplies,
  );

  /// The rules, scoring with [scoring]. Lines ignores [moves] and [time].
  @override
  IGameRules<PieceColor, PlacePiece, LinesState, ILinesEvent> createRules(
    IScoringPolicy<LinesState> scoring,
    IMoveCounted moves,
    ITimed time,
  ) => LinesRules(scoring, geometry.axes);

  /// The empty [board] and a first tray dealt from [pieces] with a
  /// `SeededRandom` seeded with [seed] (LIN-11); the state keeps [pieces] and
  /// the generator for the later trays.
  @override
  LinesState createInitialState(
    Board<PieceColor> board,
    IPieceSource<Piece<PieceColor>> pieces,
    int seed,
  ) => LinesState.initial(
    board: board,
    pieces: pieces,
    random: SeededRandom(seed),
    traySize: LinesRules.traySize,
  );

  /// A session without undo: Lines has no undo (LIN-10), so its session has
  /// no undo or redo request and keeps no history.
  @override
  GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent> createSession(
    IGameEngine<PieceColor, PlacePiece, LinesState, ILinesEvent> engine,
    IMatchState<PieceColor, PlacePiece, LinesState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
  }) => GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>(
    engine,
    initial,
    moveCounter: moveCounter,
    timer: timer,
  );

  @override
  IProgressModel createProgressModel() => const HighScoreProgress();
}
