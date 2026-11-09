import 'package:application/application.dart';
import 'package:domain/shared/game_id.dart';
import 'package:test/test.dart';

final class FakeLeaderboardGateway implements ILeaderboardGateway {
  final List<(GameId, String?, int)> submitted = [];
  Object? failure;

  @override
  Future<void> submit(GameId gameId, String? levelId, int score) async {
    final error = failure;
    if (error != null) throw error;
    submitted.add((gameId, levelId, score));
  }
}

void main() {
  group('SyncLeaderboardUseCase', () {
    test('should_send_the_score_by_game_and_level_when_it_syncs', () async {
      // Arrange
      final gateway = FakeLeaderboardGateway();
      final useCase = SyncLeaderboardUseCase(gateway);

      // Act
      await useCase.execute(
        const SyncLeaderboardRequest(GameId('fit'), 3, levelId: 'fit-01'),
      );

      // Assert
      expect(gateway.submitted, [(const GameId('fit'), 'fit-01', 3)]);
    });

    test('should_pass_the_failure_on_when_the_gateway_fails', () async {
      // Arrange
      final gateway = FakeLeaderboardGateway()..failure = StateError('offline');
      final useCase = SyncLeaderboardUseCase(gateway);

      // Act
      final syncing = useCase.execute(
        const SyncLeaderboardRequest(GameId('lines'), 120),
      );

      // Assert
      await expectLater(syncing, throwsStateError);
    });
  });
}
