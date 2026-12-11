import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/match_started.dart';
import 'package:domain/engine/events/match_resumed.dart';
import 'package:domain/engine/events/match_paused.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/i_match_event_visitor.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:application/i_use_case.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:application/use_cases/start_level_use_case.dart';
import 'package:application/use_cases/undo_move_use_case.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/shared/i_game_variant_factory.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/fit_level_factory_source.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/fit/star_brackets.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import '../support/fake_level_catalog.dart';
import 'fit_test_level.dart';

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// Keeps the result of the match it hears end with a win.
final class _FakeWinCatcher
    implements IObserver<IMatchEvent>, IMatchEventVisitor {
  final List<GameResult> results = [];

  @override
  void onEvent(IMatchEvent event) => event.accept(this);

  @override
  void visitStarted(MatchStarted event) {}

  @override
  void visitPaused(MatchPaused event) {}

  @override
  void visitResumed(MatchResumed event) {}

  @override
  void visitRejected(MoveRejected event) {}

  @override
  void visitRestored(StateRestored event) {}

  @override
  void visitWon(MatchWon event) => results.add(event.result);

  @override
  void visitLost(MatchLost event) {}
}

/// A start that keeps the requests it is given and answers with [answer],
/// so a test sees what `StartLevelUseCase` asked for.
final class _FakeStart implements IUseCase<StartGameRequest, ActionResult> {
  _FakeStart(this.answer);

  final ActionResult answer;
  final List<StartGameRequest> requests = [];

  @override
  Future<ActionResult> execute(StartGameRequest input) async {
    requests.add(input);
    return answer;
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
  const source = FitLevelFactorySource(HexGeometry());

  group('StartLevelUseCase', () {
    test(
      'should_start_with_the_chosen_level_factory_and_give_its_answer_when_its_id_is_given',
      () async {
        // Rule: APP-02.
        // Arrange: a start function that records the factory it is given.
        final factories =
            <
              IGameVariantFactory<
                PieceId,
                FitPlacement,
                Piece<PieceId>,
                FitState,
                IFitEvent,
                UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
              >
            >[];
        final start = _FakeStart(const ActionResult.rejected('fake answer'));
        final startLevel = StartLevelUseCase(catalog, source, (factory) {
          factories.add(factory);
          return start;
        });

        // Act
        final result = await startLevel.execute(_rowLevel().id);

        // Assert: one start, with the row level's factory, and its answer.
        expect(factories.single.createBoardBuilder().build().outline.size, 3);
        expect(start.requests, hasLength(1));
        expect(result.reason, 'fake answer');
      },
    );

    test('should_start_the_chosen_level_when_its_id_is_given', () async {
      // Rule: FIT-01, APP-02.
      // Arrange
      final match =
          FakeActiveMatch<
            UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
          >();
      final startLevel = StartLevelUseCase(
        catalog,
        source,
        (factory) => StartGameUseCase(
          factory,
          _FakeClock(),
          match,
          SessionObservers(
            turns: const <IObserver<IFitEvent>>[],
            match: const [],
            failures: const [],
          ),
        ),
      );

      // Act
      final result = await startLevel.execute(_rowLevel().id);

      // Assert: a started match on that level's figure, nothing placed.
      expect(result.accepted, isTrue);
      expect(match.current.phase, MatchPhase.playing);
      expect(match.current.copyState().board.outline.size, 3);
      expect(match.current.copyState().board.cellCount, 0);
    });

    test('should_report_the_chosen_level_when_its_match_is_won', () async {
      // Rule: FIT-14.
      // Arrange: the test level, started by its id, won by its solution.
      final wins = _FakeWinCatcher();
      final match =
          FakeActiveMatch<
            UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
          >();
      await StartLevelUseCase(
        catalog,
        source,
        (factory) => StartGameUseCase(
          factory,
          _FakeClock(),
          match,
          SessionObservers(
            turns: const <IObserver<IFitEvent>>[],
            match: [wins],
            failures: const [],
          ),
        ),
      ).execute(testLevel().id);
      final applyMove =
          ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(match);

      // Act
      for (final move in testSolution) {
        await applyMove.execute(move);
      }

      // Assert: the result is saved under the level that was chosen.
      expect(match.current.phase, MatchPhase.victory);
      expect(wins.results.single.levelId, testLevel().id);
    });

    test(
      'should_lose_a_star_when_the_level_is_won_over_its_minimum_moves',
      () async {
        // Rule: FIT-10, FIT-13.
        // Arrange: the test level, started by its id, its first piece placed
        // and undone, so the solution makes five moves where four suffice.
        // The scoring counts the moves the session makes only when the start
        // gives both the same counter.
        final wins = _FakeWinCatcher();
        final match =
            FakeActiveMatch<
              UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
            >();
        await StartLevelUseCase(
          catalog,
          source,
          (factory) => StartGameUseCase(
            factory,
            _FakeClock(),
            match,
            SessionObservers(
              turns: const <IObserver<IFitEvent>>[],
              match: [wins],
              failures: const [],
            ),
          ),
        ).execute(testLevel().id);
        final applyMove =
            ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(match);
        await applyMove.execute(testSolution.first);
        await UndoMoveUseCase(match).execute(const CurrentMatchRequest());

        // Act
        for (final move in testSolution) {
          await applyMove.execute(move);
        }

        // Assert: two stars, one lost to the fifth move (FIT-13).
        expect(wins.results.single.score, 2);
      },
    );

    test('should_refuse_the_start_when_the_id_is_not_in_the_catalog', () {
      // Rule: APP-02.
      // Arrange
      final unknown = LevelId('not-a-level');
      final startLevel = StartLevelUseCase(
        catalog,
        source,
        (_) => _FakeStart(const ActionResult.accepted()),
      );

      // Act
      Future<Object> start() => startLevel.execute(unknown);

      // Assert
      expect(start, throwsArgumentError);
    });
  });
}
