import '../../board/fixed_board_builder.dart';
import '../../board/i_board_builder.dart';
import '../../capabilities/i_timed.dart';
import '../../engine/commands/command_history.dart';
import '../../engine/commands/move_command.dart';
import '../../engine/decorators/timed_rules_decorator.dart';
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
/// Decorator pattern: wraps the rules in a [TimedRulesDecorator] that takes
/// the stars lost to time (FIT-13).
///
/// One factory serves one play of one level: it keeps the history the engine
/// undoes with, because the scoring policy counts the moves in that same
/// history (FIT-10). The playing time comes from [timer], the timer the engine
/// is given too.
final class FitFactory
    implements
        IGameVariantFactory<PieceId, FitPlacement, Piece<PieceId>, FitState> {
  /// Creates the factory for [level], timed by [timer].
  FitFactory(this.level, this.timer);

  /// The level being played.
  final FitLevel level;

  /// The playing time of the match.
  final ITimed timer;

  final CommandHistory<MoveCommand<PieceId, FitPlacement, FitState>> _history =
      CommandHistory();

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

  @override
  IScoringPolicy<FitState> createScoringPolicy() => FitScoring(level, _history);

  @override
  IGameRules<PieceId, FitPlacement, FitState> createRules() =>
      TimedRulesDecorator<PieceId, FitPlacement, FitState>(
        FitRules(createScoringPolicy()),
        timer,
        adjust: (points, elapsed) {
          // Only the winning turn has points; time never takes the last star.
          if (points == 0) return 0;
          final stars = points - level.starsLostToTime(elapsed);
          return stars < 1 ? 1 : stars;
        },
      );

  /// The figure, empty, with the first pieces offered. Fit has no randomness;
  /// [seed] only seeds the port the fixed list is read through.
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
      random: SeededRandom(seed),
      traySize: FitRules.traySize,
    );
  }

  /// The one history of this play (FIT-09: no limit), shared with the
  /// scoring policy.
  @override
  CommandHistory<MoveCommand<PieceId, FitPlacement, FitState>>?
  createHistory() => _history;

  @override
  IProgressModel createProgressModel() => const LevelStarsProgress();

  FixedPieceSource<Piece<PieceId>> _pieceSource() =>
      FixedPieceSource<Piece<PieceId>>(level.pieces);
}
