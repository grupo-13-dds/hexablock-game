import 'package:application/use_cases/apply_move_request.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/start_level_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/fit_level_factory_source.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/fit/star_brackets.dart';
import 'package:test/test.dart';

import '../support/fake_level_catalog.dart';
import 'fit_test_level.dart';

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// Keeps the result of the match it hears end with a win.
final class _FakeWinCatcher implements IDomainEventListener {
  final List<GameResult> results = [];

  @override
  void onEvent(IDomainEvent event) {
    if (event is MatchWon) results.add(event.result);
  }
}

/// A second level, unlike [testLevel]: a row of three cells filled by one
/// straight piece.
FitLevel _rowLevel() => FitLevel(
  id: LevelId('application-row'),
  figure: const [HexCoord(0, 0), HexCoord(1, 0), HexCoord(2, 0)],
  pieces: [
    Piece<PieceId>(
      ShapeComposite([for (var q = 0; q < 3; q++) ShapeCell(HexCoord(q, 0))]),
      const PieceId(0),
    ),
  ],
  brackets: StarBrackets(
    minimumMoves: 1,
    secondMoveLimit: 2,
    firstTimeLimit: const Duration(seconds: 10),
    secondTimeLimit: const Duration(seconds: 20),
  ),
);

void main() {
  final catalog = FakeLevelCatalog<FitLevel>({
    testLevel().id: testLevel(),
    _rowLevel().id: _rowLevel(),
  });
  final startLevel = StartLevelUseCase(
    catalog,
    const FitLevelFactorySource(HexGeometry()),
    _FakeClock(),
  );

  group('StartLevelUseCase', () {
    test('should_start_the_chosen_level_when_its_id_is_given', () async {
      // Rule: FIT-01, APP-02.
      // Arrange
      final id = _rowLevel().id;

      // Act
      final session = await startLevel.execute(id);

      // Assert: a started match on that level's figure, nothing placed.
      expect(session.phase, MatchPhase.playing);
      expect(session.copyState().board.outline.size, 3);
      expect(session.copyState().board.cellCount, 0);
    });

    test('should_report_the_chosen_level_when_its_match_is_won', () async {
      // Rule: FIT-14.
      // Arrange: the test level, started by its id, won by its solution.
      final session = await startLevel.execute(testLevel().id);
      final wins = _FakeWinCatcher();
      session.subscribe(wins);
      final applyMove = ApplyMoveUseCase<PieceId, FitPlacement, FitState>();

      // Act
      for (final move in testSolution) {
        await applyMove.execute(ApplyMoveRequest(session, move));
      }

      // Assert: the result is saved under the level that was chosen.
      expect(session.phase, MatchPhase.victory);
      expect(wins.results.single.levelId, testLevel().id);
    });

    test('should_refuse_the_start_when_the_id_is_not_in_the_catalog', () {
      // Rule: APP-02.
      // Arrange
      final unknown = LevelId('not-a-level');

      // Act
      Future<Object> start() => startLevel.execute(unknown);

      // Assert
      expect(start, throwsArgumentError);
    });
  });
}
