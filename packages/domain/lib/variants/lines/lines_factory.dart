import '../../board/i_board_builder.dart';
import '../../board/standard_board_builder.dart';
import '../../engine/commands/command_history.dart';
import '../../engine/commands/move_command.dart';
import '../../engine/decorators/bonus_multiplier_decorator.dart';
import '../../engine/i_game_rules.dart';
import '../../shared/game_id.dart';
import '../../shared/high_score_progress.dart';
import '../../shared/i_game_variant_factory.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_progress_model.dart';
import '../../shared/i_scoring_policy.dart';
import '../../shared/piece.dart';
import '../../shared/seeded_random.dart';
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
/// Decorator pattern: wraps the rules in the streak multiplier.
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
      StandardBoardBuilder<Color>(radius: _radius);

  @override
  IPieceSource<Piece<Color>> createPieceSource() => LinesPieceSource();

  @override
  IScoringPolicy<LinesState> createScoringPolicy() => const LinesScoring();

  @override
  IGameRules<Color, PlacePiece, LinesState> createRules() =>
      BonusMultiplierDecorator<Color, PlacePiece, LinesState>(
        LinesRules(createPieceSource(), createScoringPolicy()),
        factor: LinesRules.streakFactor,
        when: (result) => result.state.streak >= LinesRules.streakThreshold,
      );

  @override
  LinesState createInitialState(int seed) => LinesState.initial(
    board: createBoardBuilder().build(),
    pieces: createPieceSource(),
    random: SeededRandom(seed),
    traySize: LinesRules.traySize,
  );

  @override
  CommandHistory<MoveCommand<Color, PlacePiece, LinesState>>? createHistory() =>
      null;

  @override
  IProgressModel createProgressModel() => const HighScoreProgress();
}
