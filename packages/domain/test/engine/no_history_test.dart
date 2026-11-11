import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/commands/no_history.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

void main() {
  group('NoHistory', () {
    test('should_run_the_command_when_a_command_is_run', () {
      // Rule: LIN-10.
      // Arrange
      const history = NoHistory();
      final engine = GameEngine<FakeCell, int, FakeState>(
        FakeRules(),
        FakeState(),
        random: SeededRandom(1),
        moveCounter: MoveCounter(),
        timer: MatchTimer(FakeClock()),
        history: history,
        initial: const MenuState(),
      );

      // Act
      final ran = history.run(MoveCommand<FakeCell, int, FakeState>(engine, 3));

      // Assert
      expect(ran, isTrue);
      expect(engine.state.counter, 3);
    });

    test('should_record_nothing_when_a_command_was_run', () {
      // Rule: LIN-10.
      // Arrange
      const history = NoHistory();
      final engine = GameEngine<FakeCell, int, FakeState>(
        FakeRules(),
        FakeState(),
        random: SeededRandom(1),
        moveCounter: MoveCounter(),
        timer: MatchTimer(FakeClock()),
        history: history,
        initial: const MenuState(),
      );

      // Act
      history.run(MoveCommand<FakeCell, int, FakeState>(engine, 3));

      // Assert
      expect(history.canUndo, isFalse);
      expect(history.canRedo, isFalse);
    });

    test('should_refuse_undo_and_redo_when_a_command_was_run', () {
      // Rule: LIN-10.
      // Arrange
      const history = NoHistory();
      final engine = GameEngine<FakeCell, int, FakeState>(
        FakeRules(),
        FakeState(),
        random: SeededRandom(1),
        moveCounter: MoveCounter(),
        timer: MatchTimer(FakeClock()),
        history: history,
        initial: const MenuState(),
      );
      history.run(MoveCommand<FakeCell, int, FakeState>(engine, 3));

      // Act
      final results = [history.undo(), history.redo()];

      // Assert: nothing taken back; the move stays.
      expect(results, [false, false]);
      expect(engine.state.counter, 3);
    });
  });
}
