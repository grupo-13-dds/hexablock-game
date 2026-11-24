import 'package:application/use_cases/apply_move_request.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/high_score_progress.dart';
import 'package:domain/shared/level_stars_progress.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

import '../support/fake_progress_repository.dart';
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

const _lines = GameId('lines');
const _fit = GameId('fit');

void main() {
  group('SaveProgressUseCase', () {
    test('should_save_the_higher_score_when_a_game_beats_it', () async {
      // Rule: APP-09.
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
      expect(progress.highScore, 250);
      expect((await repository.load(_lines)).highScore, 250);
    });

    test('should_keep_the_saved_score_when_a_game_scores_less', () async {
      // Rule: APP-09.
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
      expect(progress.highScore, 250);
      expect((await repository.load(_lines)).highScore, 250);
    });

    test(
      'should_save_the_level_stars_when_a_fit_level_is_won_through_the_use_cases',
      () async {
        // Rule: FIT-14, APP-09.
        // Arrange: a Fit match whose win is heard, as a screen will hear it.
        final repository = FakeProgressRepository();
        final factory = FitFactory(testLevel(), const HexGeometry());
        final save = SaveProgressUseCase(
          repository,
          factory.gameId,
          factory.createProgressModel(),
        );
        final session = await StartGameUseCase(
          factory,
          _FakeClock(),
        ).execute(const StartGameRequest(seed: 1));
        final wins = _FakeWinCatcher();
        session.subscribe(wins);
        final applyMove = ApplyMoveUseCase<PieceId, FitPlacement, FitState>();
        for (final move in testSolution) {
          await applyMove.execute(ApplyMoveRequest(session, move));
        }

        // Act
        final progress = await save.execute(wins.results.single);

        // Assert: the level's stars are kept under its id.
        final stars = progress.starsFor(testLevel().id);
        expect(stars, inInclusiveRange(1, 3));
        expect((await repository.load(_fit)).starsFor(testLevel().id), stars);
      },
    );

    test('should_keep_the_best_stars_when_a_level_is_won_with_fewer', () async {
      // Rule: FIT-14, APP-09.
      // Arrange: level won with 3 stars.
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
      expect(progress.starsFor(level), 3);
      expect(repository.saves, 2);
    });
  });
}
