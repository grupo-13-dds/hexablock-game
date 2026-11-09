import 'package:application/application.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

import '../support/fake_game.dart';

void main() {
  group('SaveProgressUseCase', () {
    test('should_save_the_new_high_score_when_the_match_beats_it', () async {
      // Arrange
      final session = await startFakeGame();
      await playAll(session, [4, 6]);
      final repository = FakeProgressRepository();
      final useCase = SaveProgressUseCase<FakeCell, int, FakeState>(repository);

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect(
        (response.improved, repository.saved[const GameId('fake')]?.highScore),
        (true, 10),
      );
    });

    test('should_not_save_when_the_match_does_not_beat_the_progress', () async {
      // Arrange
      final session = await startFakeGame();
      await playAll(session, [10]);
      final repository = FakeProgressRepository()
        ..saved[const GameId('fake')] = Progress(highScore: 99);
      final useCase = SaveProgressUseCase<FakeCell, int, FakeState>(repository);

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect((response.improved, repository.saves), (false, 0));
    });

    test(
      'should_pass_a_generic_result_to_the_progress_model_when_the_match_ends',
      () async {
        // Arrange
        final clock = FakeClock();
        final factory = FakeFactory();
        final session = await startFakeGame(factory: factory, clock: clock);
        clock.time = const Duration(seconds: 8);
        await playAll(session, [-5]);
        final useCase = SaveProgressUseCase<FakeCell, int, FakeState>(
          FakeProgressRepository(),
        );

        // Act
        await useCase.execute(SessionRequest(session));

        // Assert
        final result = factory.progressModel.results.single;
        expect(
          (result.score, result.won, result.elapsed, result.levelId),
          (5, false, const Duration(seconds: 8), null),
        );
      },
    );

    test('should_throw_when_the_match_has_not_ended', () async {
      // Arrange
      final session = await startFakeGame();
      await playAll(session, [2]);
      final useCase = SaveProgressUseCase<FakeCell, int, FakeState>(
        FakeProgressRepository(),
      );

      // Act
      final saving = useCase.execute(SessionRequest(session));

      // Assert
      await expectLater(saving, throwsStateError);
    });
  });
}
