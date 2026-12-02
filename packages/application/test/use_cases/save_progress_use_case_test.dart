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
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/high_score_progress.dart';
import 'package:domain/shared/level_stars_progress.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import '../support/fake_progress_repository.dart';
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

const _lines = GameId('lines');
const _fit = GameId('fit');

void main() {
  group('SaveProgressUseCase', () {
    test('should_save_the_higher_score_when_a_game_beats_it', () async {
      // Rule: LIN-12, APP-09.
      // Arrange: a saved high score of 100.
      final repository = FakeProgressRepository();
      final save = SaveProgressUseCase(
        repository,
        _lines,
        const HighScoreProgress(),
      );
      await save.execute(const GameResult(100, false, Duration.zero));

      // Act
      final progress = await save.execute(
        const GameResult(250, false, Duration.zero),
      );

      // Assert: returned and stored.
      expect(progress.scoreFor(LevelId.none), 250);
      expect((await repository.load(_lines)).scoreFor(LevelId.none), 250);
    });

    test('should_keep_the_saved_score_when_a_game_scores_less', () async {
      // Rule: LIN-12, APP-09.
      // Arrange
      final repository = FakeProgressRepository();
      final save = SaveProgressUseCase(
        repository,
        _lines,
        const HighScoreProgress(),
      );
      await save.execute(const GameResult(250, false, Duration.zero));

      // Act
      final progress = await save.execute(
        const GameResult(90, false, Duration.zero),
      );

      // Assert
      expect(progress.scoreFor(LevelId.none), 250);
      expect((await repository.load(_lines)).scoreFor(LevelId.none), 250);
    });

    test(
      'should_save_the_level_stars_when_a_fit_level_is_won_through_the_use_cases',
      () async {
        // Rule: FIT-14, APP-09.
        // Arrange: a Fit match whose win is heard, as a screen will hear it.
        final wins = _FakeWinCatcher();
        final repository = FakeProgressRepository();
        final factory = FitFactory(testLevel(), const HexGeometry());
        final save = SaveProgressUseCase(
          repository,
          factory.gameId,
          factory.createProgressModel(),
        );
        final match =
            FakeActiveMatch<
              UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
            >();
        await StartGameUseCase(
          factory,
          _FakeClock(),
          match,
          SessionObservers(
            turns: const <IObserver<IFitEvent>>[],
            match: [wins],
            failures: const [],
          ),
        ).execute(const StartGameRequest(seed: 1));
        final applyMove =
            ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(match);
        for (final move in testSolution) {
          await applyMove.execute(move);
        }

        // Act
        final progress = await save.execute(wins.results.single);

        // Assert: the level's stars are kept under its id.
        final stars = progress.scoreFor(testLevel().id);
        expect(stars, inInclusiveRange(1, 3));
        expect((await repository.load(_fit)).scoreFor(testLevel().id), stars);
      },
    );

    test('should_keep_the_best_stars_when_a_level_is_won_with_fewer', () async {
      // Rule: FIT-14, APP-09.
      // Arrange: level won with 3 stars; the worse play changes nothing, so
      // nothing is saved for it.
      final level = LevelId('fit-01');
      final repository = FakeProgressRepository();
      final save = SaveProgressUseCase(
        repository,
        _fit,
        const LevelStarsProgress(),
      );
      await save.execute(GameResult(3, true, Duration.zero, levelId: level));

      // Act
      final progress = await save.execute(
        GameResult(1, true, Duration.zero, levelId: level),
      );

      // Assert
      expect(progress.scoreFor(level), 3);
      expect(repository.saves, 1);
    });

    test(
      'should_save_the_faster_time_when_a_level_is_won_again_with_the_same_stars',
      () async {
        // Rule: FIT-14.
        // Arrange: level won with 2 stars in 45 s.
        final level = LevelId('fit-01');
        final repository = FakeProgressRepository();
        final save = SaveProgressUseCase(
          repository,
          _fit,
          const LevelStarsProgress(),
        );
        await save.execute(
          GameResult(2, true, const Duration(seconds: 45), levelId: level),
        );

        // Act
        await save.execute(
          GameResult(2, true, const Duration(seconds: 30), levelId: level),
        );

        // Assert
        final saved = await repository.load(_fit);
        expect(saved.scoreFor(level), 2);
        expect(saved.bests[level]?.elapsed, const Duration(seconds: 30));
      },
    );
  });
}
