import '../../board/fixed_board_builder.dart';
import '../../board/i_board_builder.dart';
import '../../capabilities/i_move_counted.dart';
import '../../capabilities/i_timed.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/commands/command_history.dart';
import '../../engine/commands/move_command.dart';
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
import '../../shared/seeded_random.dart';
import 'fit_level.dart';
import 'fit_placement.dart';
import 'fit_rules.dart';
import 'fit_scoring.dart';
import 'fit_state.dart';
import 'piece_id.dart';

/// Produces every part of one Hexa Fit level: board builder, piece source,
/// scoring policy, rules, initial state, history and progress model.
///
/// Abstract Factory pattern: the concrete factory of the Fit family.
/// Decorator pattern: wraps the scoring policy in a [TimedScoring] that takes
/// the stars lost to time (FIT-13), so time is counted once, there.
///
/// It keeps only the [level]: the moves made and the playing time reach the
/// scoring policy as parameters, read-only, from the engine's counter and
/// timer (FIT-10, FIT-11).
final class FitFactory
    implements
        IGameVariantFactory<PieceId, FitPlacement, Piece<PieceId>, FitState> {
  /// Creates the factory for [level].
  FitFactory(this.level);

  /// The level being played.
  final FitLevel level;

  @override
  GameId get gameId => const GameId('fit');

  /// The level's figure. A figure has only empty cells and holes, so any
  /// other token is an error.
  @override
  IBoardBuilder<PieceId> createBoardBuilder() => FixedBoardBuilder<PieceId>(
    (token) => throw FormatException(
      'A Fit figure has only "." cells and "-" holes',
      token,
    ),
  ).fromLayout(level.layout);

  @override
  IPieceSource<Piece<PieceId>> createPieceSource() => _pieceSource();

  /// [FitScoring], which counts the [moves], wrapped in a [TimedScoring] that
  /// reads the playing [time].
  @override
  IScoringPolicy<FitState> createScoringPolicy(
    IMoveCounted moves,
    ITimed time,
  ) => TimedScoring<FitState>(
    FitScoring(level, moves),
    time,
    adjust: (points, elapsed) {
      // Only the winning turn has points; time never takes the last star.
      if (points == 0) return 0;
      final stars = points - level.starsLostToTime(elapsed);
      return stars < 1 ? 1 : stars;
    },
  );

  /// The rules, scoring with [scoring] and refilling the tray with [random].
  /// The rules need neither [moves] nor [time]: only the scoring reads them.
  /// Fit's fixed piece source draws nothing from [random].
  @override
  IGameRules<PieceId, FitPlacement, FitState> createRules(
    IScoringPolicy<FitState> scoring,
    IMoveCounted moves,
    ITimed time,
    IRandomSource random,
  ) => FitRules(scoring, random);

  /// The figure, empty, with the first pieces offered. Fit has no randomness,
  /// so [seed] changes nothing: the fixed source ignores the generator.
  ///
  /// Throws [ArgumentError] when the pieces do not cover exactly as many cells
  /// as the figure has (FIT-02, FIT-07).
  @override
  FitState createInitialState(int seed) {
    final board = createBoardBuilder().build();
    var area = 0;
    for (final piece in level.pieces) {
      area += piece.footprint.size;
    }
    if (area != board.outline.size) {
      throw ArgumentError(
        'Level ${level.id}: the pieces cover $area cells but the figure has '
        '${board.outline.size}.',
      );
    }
    return FitState.initial(
      board: board,
      pieces: _pieceSource(),
      traySize: FitRules.traySize,
      // Fit draws nothing, so any generator deals the same pieces. Section E
      // replaces this with the engine's generator, passed as a parameter.
      random: SeededRandom(seed),
    );
  }

  /// A new history for one play, with no limit (FIT-09).
  ///
  /// Until the engine owns the move counter, the caller must pass this same
  /// history to [createScoringPolicy] as its `IMoveCounted`, so the stars
  /// count the moves the engine records (FIT-10).
  @override
  CommandHistory<MoveCommand<PieceId, FitPlacement, FitState>>?
  createHistory() => CommandHistory();

  @override
  IProgressModel createProgressModel() => const LevelStarsProgress();

  FixedPieceSource<Piece<PieceId>> _pieceSource() =>
      FixedPieceSource<Piece<PieceId>>(level.pieces);
}
