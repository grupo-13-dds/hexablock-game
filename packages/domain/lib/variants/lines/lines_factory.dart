import '../../board/i_board_builder.dart';
import '../../board/shape_board_builder.dart';
import '../../engine/commands/command_history.dart';
import '../../engine/decorators/bonus_multiplier_decorator.dart';
import '../../engine/i_game_rules.dart';
import '../../geometry/shape_outlines.dart';
import '../../shared/game_id.dart';
import '../../shared/high_score_progress.dart';
import '../../shared/i_game_variant_factory.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_progress_model.dart';
import '../../shared/i_scoring_policy.dart';
import '../../shared/piece.dart';
import '../../shared/seeded_random.dart';
import '../../shared/weighted_piece_source.dart';
import 'color.dart';
import 'lines_config.dart';
import 'lines_rules.dart';
import 'lines_scoring.dart';
import 'lines_state.dart';
import 'place_piece.dart';

/// Produces every part of a Hexa Lines game: board builder, piece source,
/// scoring policy, rules, initial state and progress model.
///
/// Abstract Factory pattern: the concrete factory of the Lines family.
/// Builder pattern: hands out the board builder. Decorator pattern: wraps the
/// rules in the streak multiplier.
final class LinesFactory
    implements
        IGameVariantFactory<Color, PlacePiece, Piece<Color>, LinesState> {
  /// Creates the factory; without a [config] it uses the default one.
  LinesFactory([LinesConfig? config]) : _config = config ?? LinesConfig();

  final LinesConfig _config;

  @override
  GameId get gameId => const GameId('lines');

  @override
  IBoardBuilder<Color> createBoardBuilder() =>
      ShapeBoardBuilder<Color>()
        ..withShape(ShapeOutlines.hexagon(_config.radius));

  @override
  IPieceSource<Piece<Color>> createPieceSource() =>
      WeightedPieceSource<Piece<Color>>(_config.catalog);

  @override
  IScoringPolicy<LinesState> createScoringPolicy() => LinesScoring(_config);

  @override
  IGameRules<Color, PlacePiece, LinesState> createRules() =>
      BonusMultiplierDecorator<Color, PlacePiece, LinesState>(
        LinesRules(createPieceSource(), createScoringPolicy()),
        factor: _config.streakFactor,
        when: (result) => result.state.streak >= 2,
      );

  @override
  LinesState createInitialState(int seed) {
    final random = SeededRandom(seed);
    final source = createPieceSource();
    return LinesState(
      board: createBoardBuilder().build(),
      tray: [for (var i = 0; i < _config.traySize; i++) source.next(random)],
      random: random,
    );
  }

  @override
  CommandHistory? createHistory() => null;

  @override
  IProgressModel createProgressModel() => const HighScoreProgress();
}
