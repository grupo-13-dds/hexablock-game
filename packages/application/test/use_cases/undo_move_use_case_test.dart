import 'package:application/application.dart';
import 'package:test/test.dart';

import '../support/fake_game.dart';

void main() {
  group('UndoMoveUseCase', () {
    test('should_restore_the_previous_state_when_a_move_was_played', () async {
      // Arrange
      final session = await startFakeGame();
      await playAll(session, [2, 3]);
      const useCase = UndoMoveUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect(
        (response.accepted, response.state.counter, response.canRedo),
        (true, 2, true),
      );
    });

    test('should_refuse_when_the_game_has_no_undo', () async {
      // Arrange
      final session = await startFakeGame(
        factory: FakeFactory(withUndo: false),
      );
      await playAll(session, [2]);
      const useCase = UndoMoveUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect((response.accepted, response.state.counter), (false, 2));
    });

    test('should_refuse_when_no_move_was_played', () async {
      // Arrange
      final session = await startFakeGame();
      const useCase = UndoMoveUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect(response.accepted, isFalse);
    });
  });
}
