import '../../geometry/hex_geometry.dart';
import '../../board/i_board_builder.dart';
import '../../board/hexagon_board_builder.dart';
import '../../capabilities/i_move_counted.dart';
import '../../capabilities/i_timed.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/commands/i_command_history.dart';
import '../../engine/commands/no_history.dart';
import '../../engine/decorators/bonus_multiplier_scoring.dart';
import '../../engine/i_game_rules.dart';
import '../../shared/game_id.dart';
import '../../shared/high_score_progress.dart';
import '../../shared/i_game_variant_factory.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_progress_model.dart';
import '../../shared/i_scoring_policy.dart';
import '../../shared/piece.dart';
import 'color.dart';
import 'lines_piece_source.dart';
import 'lines_rules.dart';
import 'lines_scoring.dart';
import 'lines_state.dart';
import 'place_piece.dart';

/// Produces every part of a Hexa Lines game: board builder, piece source,
/// scoring policy, rules, initial state and progress model.
///
/// Abstract Factory pattern: the concrete factory of the Lines family.
/// Decorator pattern: wraps the scoring policy in the streak multiplier.
final class LinesFactory
    implements
        IGameVariantFactory<Color, PlacePiece, Piece<Color>, LinesState> {
  /// Creates the factory of Hexa Lines.
  const LinesFactory();

  /// The board radius of the assignment: 4 gives 61 cells.
  static const int _radius = 4;

  @override
  GameId get gameId => const GameId('lines');

  @override
  IBoardBuilder<Color> createBoardBuilder() =>
      HexagonBoardBuilder<Color>(const HexGeometry(), radius: _radius);

  @override
  IPieceSource<Piece<Color>> createPieceSource() => LinesPieceSource();

  /// [LinesScoring], doubled from the second clearing turn in a row
  /// (LIN-08). The streak lives in the state, so the policy keeps nothing
  /// between turns. Lines needs neither [moves] nor [time].
  @override
  IScoringPolicy<LinesState> createScoringPolicy(
    IMoveCounted moves,
    ITimed time,
  ) => BonusMultiplierScoring<LinesState>(
    const LinesScoring(),
    factor: LinesRules.streakFactor,
    when: (before, after, events) => after.streak >= LinesRules.streakThreshold,
  );

  /// The rules, scoring with [scoring] and dealing new trays with [random].
  /// Lines ignores [moves] and [time].
  @override
  IGameRules<Color, PlacePiece, LinesState> createRules(
    IScoringPolicy<LinesState> scoring,
    IMoveCounted moves,
    ITimed time,
    IRandomSource random,
  ) => LinesRules(
    createPieceSource(),
    scoring,
    random,
    const HexGeometry().axes,
  );

  /// The empty board and a first tray dealt with [random].
  @override
  LinesState createInitialState(IRandomSource random) => LinesState.initial(
    board: createBoardBuilder().build(),
    pieces: createPieceSource(),
    random: random,
    traySize: LinesRules.traySize,
  );

  /// The Null Object history: Lines has no undo (LIN-10), so its moves run
  /// and none is kept.
  @override
  ICommandHistory createHistory() => const NoHistory();

  @override
  IProgressModel createProgressModel() => const HighScoreProgress();
}
