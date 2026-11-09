import 'package:application/application.dart';
import 'package:test/test.dart';

import '../support/fake_game.dart';

void main() {
  group('RedoMoveUseCase', () {
    test('should_play_the_move_again_when_it_was_undone', () async {
      // Arrange
      final session = await startFakeGame();
      await playAll(session, [2, 3]);
      await const UndoMoveUseCase<FakeCell, int, FakeState>().execute(
        SessionRequest(session),
      );
      const useCase = RedoMoveUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect((response.accepted, response.state.counter), (true, 5));
    });

    test('should_refuse_when_nothing_was_undone', () async {
      // Arrange
      final session = await startFakeGame();
      await playAll(session, [2]);
      const useCase = RedoMoveUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect(response.accepted, isFalse);
    });

    test('should_refuse_when_the_game_has_no_undo', () async {
      // Arrange
      final session = await startFakeGame(
        factory: FakeFactory(withUndo: false),
      );
      const useCase = RedoMoveUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect(response.accepted, isFalse);
    });
  });
}
