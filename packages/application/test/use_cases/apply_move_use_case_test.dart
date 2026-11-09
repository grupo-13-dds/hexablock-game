import 'package:application/application.dart';
import 'package:domain/engine/outcome.dart';
import 'package:test/test.dart';

import '../support/fake_game.dart';

void main() {
  group('ApplyMoveUseCase', () {
    test('should_return_the_new_state_when_the_move_is_legal', () async {
      // Arrange
      final session = await startFakeGame();
      const useCase = ApplyMoveUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(ApplyMoveRequest(session, 3));

      // Assert
      expect(
        (response.accepted, response.state.counter, response.score),
        (true, 3, 3),
      );
    });

    test('should_refuse_the_move_when_the_rules_reject_it', () async {
      // Arrange
      final session = await startFakeGame();
      const useCase = ApplyMoveUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(ApplyMoveRequest(session, 0));

      // Assert
      expect((response.accepted, response.state.counter), (false, 0));
    });

    test('should_report_the_victory_when_the_move_wins_the_match', () async {
      // Arrange
      final session = await startFakeGame();
      const useCase = ApplyMoveUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(ApplyMoveRequest(session, 10));

      // Assert
      expect((response.outcome, response.phase), (Outcome.won, 'victory'));
    });

    test('should_offer_undo_when_the_game_has_a_history', () async {
      // Arrange
      final session = await startFakeGame();
      const useCase = ApplyMoveUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(ApplyMoveRequest(session, 2));

      // Assert
      expect(response.canUndo, isTrue);
    });

    test(
      'should_announce_the_turn_to_listeners_when_a_move_is_played',
      () async {
        // Arrange
        final session = await startFakeGame();
        final listener = FakeRecordingListener();
        session.subscribe(listener);
        const useCase = ApplyMoveUseCase<FakeCell, int, FakeState>();

        // Act
        await useCase.execute(ApplyMoveRequest(session, 2));

        // Assert
        expect(listener.names, isNotEmpty);
      },
    );
  });
}
