import 'package:application/application.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/shared/game_id.dart';
import 'package:test/test.dart';

import '../support/fake_game.dart';

void main() {
  group('StartGameUseCase', () {
    test('should_return_a_playing_session_when_the_game_starts', () async {
      // Arrange
      final useCase = StartGameUseCase<FakeCell, int, int, FakeState>(
        providers: FakeProvider(FakeFactory()),
        clock: FakeClock(),
        seeds: const FakeFixedRandom(7),
      );

      // Act
      final session = await useCase.execute(const StartGameRequest());

      // Assert
      expect(
        (session.gameId, session.phase, session.outcome, session.score),
        (const GameId('fake'), 'playing', Outcome.playing, 0),
      );
    });

    test(
      'should_ask_the_provider_for_the_level_when_a_level_is_requested',
      () async {
        // Arrange
        final provider = FakeProvider(FakeFactory());
        final useCase = StartGameUseCase<FakeCell, int, int, FakeState>(
          providers: provider,
          clock: FakeClock(),
          seeds: const FakeFixedRandom(7),
        );

        // Act
        final session = await useCase.execute(
          const StartGameRequest(levelId: 'level-3'),
        );

        // Assert
        expect(provider.levelIds, ['level-3']);
        expect(session.levelId, 'level-3');
      },
    );

    test('should_use_the_requested_seed_when_the_request_has_one', () async {
      // Arrange
      final useCase = StartGameUseCase<FakeCell, int, int, FakeState>(
        providers: FakeProvider(FakeFactory()),
        clock: FakeClock(),
        seeds: const FakeFixedRandom(7),
      );

      // Act
      final session = await useCase.execute(const StartGameRequest(seed: 42));

      // Assert
      expect(session.state.seed, 42);
    });

    test('should_draw_a_seed_when_the_request_has_none', () async {
      // Arrange
      final useCase = StartGameUseCase<FakeCell, int, int, FakeState>(
        providers: FakeProvider(FakeFactory()),
        clock: FakeClock(),
        seeds: const FakeFixedRandom(7),
      );

      // Act
      final session = await useCase.execute(const StartGameRequest());

      // Assert
      expect(session.state.seed, 7);
    });

    test('should_give_each_match_its_own_timer_when_two_games_start', () async {
      // Arrange
      final provider = FakeProvider(FakeFactory());
      final useCase = StartGameUseCase<FakeCell, int, int, FakeState>(
        providers: provider,
        clock: FakeClock(),
        seeds: const FakeFixedRandom(7),
      );

      // Act
      await useCase.execute(const StartGameRequest());
      await useCase.execute(const StartGameRequest());

      // Assert
      expect(identical(provider.timers[0], provider.timers[1]), isFalse);
    });

    test(
      'should_measure_the_session_with_the_clock_when_time_passes',
      () async {
        // Arrange
        final clock = FakeClock();
        final session = await startFakeGame(clock: clock);

        // Act
        clock.time = const Duration(seconds: 12);

        // Assert
        expect(session.elapsed, const Duration(seconds: 12));
      },
    );
  });
}
