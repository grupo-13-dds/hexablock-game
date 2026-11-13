import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/commands/no_history.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

void main() {
  group('NoHistory', () {
    test('should_keep_nothing_when_a_command_is_recorded', () {
      // Rule: LIN-10.
      // Arrange
      const history = NoHistory();
      final engine = fakeEngine(history: history);

      // Act
      history.record(
        MoveCommand<FakeCell, int, FakeState>(engine, 3)..execute(),
      );

      // Assert
      expect(history.canUndo, isFalse);
      expect(history.canRedo, isFalse);
    });

    test('should_refuse_undo_and_redo_when_a_command_was_recorded', () {
      // Rule: LIN-10.
      // Arrange
      const history = NoHistory();
      final engine = fakeEngine(history: history);
      history.record(
        MoveCommand<FakeCell, int, FakeState>(engine, 3)..execute(),
      );

      // Act
      final results = [history.undo(), history.redo()];

      // Assert: nothing taken back; the move stays.
      expect(results, [false, false]);
      expect(engine.state.counter, 3);
    });
  });
}
