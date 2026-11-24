import '../../board/board.dart';
import '../../geometry/i_grid_geometry.dart';
import '../../board/fixed_board_builder.dart';
import '../../board/i_board_builder.dart';
import '../../capabilities/i_move_counted.dart';
import '../../capabilities/i_timed.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/commands/command_history.dart';
import '../../engine/events/i_listener_error_sink.dart';
import '../../engine/i_game_engine.dart';
import '../../engine/i_match_timer.dart';
import '../../engine/i_move_counter.dart';
import '../../engine/states/i_match_state.dart';
import '../../engine/undoable_game_session.dart';
import '../../engine/decorators/timed_scoring.dart';
import '../../engine/i_game_rules.dart';
import '../../shared/fixed_piece_source.dart';
import '../../shared/game_id.dart';
import '../../shared/i_game_variant_factory.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_progress_model.dart';
import '../../shared/i_scoring_policy.dart';
import '../../shared/level_stars_progress.dart';
import '../../shared/piece.dart';
import 'fit_level.dart';
import 'fit_placement.dart';
import 'fit_rules.dart';
import 'fit_scoring.dart';
import 'fit_state.dart';
import 'piece_id.dart';

/// Produces every part of one Hexa Fit level: board builder, piece source,
/// scoring policy, rules, initial state, session and progress model.
///
/// Abstract Factory pattern: the concrete factory of the Fit family.
/// Decorator pattern: wraps the scoring policy in a [TimedScoring] that takes
/// the stars lost to time (FIT-13), so time is counted once, there.
///
/// It keeps only the [level]: the moves made and the playing time reach the
/// scoring policy as parameters, read-only, from the session's counter and
/// timer (FIT-10, FIT-11).
final class FitFactory
    implements
        IGameVariantFactory<
          PieceId,
          FitPlacement,
          Piece<PieceId>,
          FitState,
          UndoableGameSession<PieceId, FitPlacement, FitState>
        > {
  /// Creates the factory for [level], on the grid [geometry] describes.
  FitFactory(this.level, this.geometry);

  /// The level being played.
  final FitLevel level;

  /// The grid the level's figure is read on.
  final IGridGeometry geometry;

  @override
  GameId get gameId => const GameId('fit');

  /// The level's figure. A figure has only empty cells and holes, so any
  /// other token is an error.
  @override
  IBoardBuilder<PieceId> createBoardBuilder() => FixedBoardBuilder<PieceId>(
    geometry,
    (token) => throw FormatException(
      'A Fit figure has only "." cells and "-" holes',
      token,
    ),
    level.layout,
  );

  @override
  IPieceSource<Piece<PieceId>> createPieceSource() =>
      FixedPieceSource<Piece<PieceId>>(level.pieces);

  /// [FitScoring], which counts the [moves], wrapped in a [TimedScoring] that
  /// reads the playing [time].
  @override
  IScoringPolicy<FitState> createScoringPolicy(
    IMoveCounted moves,
    ITimed time,
  ) {
    final stars = FitScoring(level.brackets, moves);
    return TimedScoring<FitState>(stars, time, adjust: stars.starsAfterTime);
  }

  /// The rules, scoring with [scoring]. The rules need neither [moves] nor
  /// [time]: only the scoring reads them.
  @override
  IGameRules<PieceId, FitPlacement, FitState> createRules(
    IScoringPolicy<FitState> scoring,
    IMoveCounted moves,
    ITimed time,
  ) => FitRules(scoring, level.id);

  /// The figure, [board], empty, with the first pieces offered from
  /// [pieces]. Fit has no randomness: the fixed source draws nothing from
  /// [random], so its match is given a `NoRandom`.
  ///
  /// Throws [ArgumentError] when the level's pieces do not cover exactly as
  /// many cells as [board] has (FIT-02, FIT-07), which also catches a board
  /// built for another level.
  @override
  FitState createInitialState(
    Board<PieceId> board,
    IPieceSource<Piece<PieceId>> pieces,
    IRandomSource random,
  ) {
    var area = 0;
    for (final piece in level.pieces) {
      area += piece.footprint.size;
    }
    if (area != board.outline.size) {
      throw ArgumentError(
        'Level ${level.id.value}: the pieces cover $area cells but the figure has '
        '${board.outline.size}.',
      );
    }
    return FitState.initial(
      board: board,
      pieces: pieces,
      traySize: FitRules.traySize,
      random: random,
    );
  }

  /// A session with undo, whose new history keeps every move (FIT-09).
  @override
  UndoableGameSession<PieceId, FitPlacement, FitState> createSession(
    IGameEngine<PieceId, FitPlacement, FitState> engine,
    IMatchState<PieceId, FitPlacement, FitState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
    required IListenerErrorSink listenerErrors,
  }) => UndoableGameSession<PieceId, FitPlacement, FitState>(
    engine,
    initial,
    moveCounter: moveCounter,
    timer: timer,
    listenerErrors: listenerErrors,
    history: CommandHistory(),
  );

  @override
  IProgressModel createProgressModel() => const LevelStarsProgress();
}
