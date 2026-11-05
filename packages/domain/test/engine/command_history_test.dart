import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/commands/i_command.dart';
import 'package:domain/engine/commands/state_memento.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

final class _FakeCommand implements ICommand {
  _FakeCommand(this.log, this.name, {this.works = true});
  final List<String> log;
  final String name;
  bool works;

  @override
  bool execute() {
    log.add('do $name');
    return works;
  }

  @override
  void undo() => log.add('undo $name');
}

void main() {
  group('CommandHistory', () {
    test('should_keep_the_command_when_it_takes_effect', () {
      // Arrange
      final history = CommandHistory();

      // Act
      final ran = history.run(_FakeCommand([], 'a'));

      // Assert
      expect(ran, isTrue);
      expect(history.canUndo, isTrue);
    });

    test('should_not_keep_the_command_when_execute_returns_false', () {
      // Arrange
      final history = CommandHistory();

      // Act
      final ran = history.run(_FakeCommand([], 'a', works: false));

      // Assert
      expect(ran, isFalse);
      expect(history.canUndo, isFalse);
    });

    test('should_undo_in_reverse_order_when_undone_twice', () {
      // Arrange
      final log = <String>[];
      final history = CommandHistory()
        ..run(_FakeCommand(log, 'a'))
        ..run(_FakeCommand(log, 'b'));
      log.clear();

      // Act
      history
        ..undo()
        ..undo();

      // Assert
      expect(log, ['undo b', 'undo a']);
    });

    test('should_execute_again_and_return_the_command_when_redone', () {
      // Arrange
      final log = <String>[];
      final command = _FakeCommand(log, 'a');
      final history = CommandHistory()..run(command);
      history.undo();
      log.clear();

      // Act
      final redone = history.redo();

      // Assert
      expect(redone, same(command));
      expect(log, ['do a']);
      expect(history.canRedo, isFalse);
    });

    test('should_clear_redo_when_a_new_command_runs', () {
      // Arrange
      final history = CommandHistory()..run(_FakeCommand([], 'a'));
      history.undo();

      // Act
      history.run(_FakeCommand([], 'b'));

      // Assert
      expect(history.canRedo, isFalse);
    });

    test('should_drop_the_oldest_when_depth_is_exceeded', () {
      // Arrange
      final log = <String>[];
      final history = CommandHistory(maxDepth: 2)
        ..run(_FakeCommand(log, 'a'))
        ..run(_FakeCommand(log, 'b'))
        ..run(_FakeCommand(log, 'c'));
      log.clear();

      // Act
      final results = [history.undo(), history.undo(), history.undo()];

      // Assert
      expect(results, [true, true, false]);
      expect(log, ['undo c', 'undo b']);
    });

    test('should_keep_the_redo_when_redo_execute_fails', () {
      // Arrange
      final command = _FakeCommand([], 'a');
      final history = CommandHistory()..run(command);
      history.undo();
      command.works = false;

      // Act
      final redone = history.redo();

      // Assert
      expect(redone, same(command));
      expect(history.canRedo, isTrue);
    });

    test('should_reject_a_depth_below_one_when_created', () {
      // Arrange / Act / Assert
      expect(() => CommandHistory(maxDepth: 0), throwsArgumentError);
    });

    test('should_report_nothing_done_when_empty', () {
      // Arrange
      final history = CommandHistory();

      // Act / Assert
      expect(history.undo(), isFalse);
      expect(history.redo(), isNull);
    });
  });

  group('StateMemento', () {
    test('should_keep_the_saved_values_when_the_live_state_changes', () {
      // Arrange
      final state = FakeState(counter: 4);
      final memento = StateMemento<FakeState>(state);

      // Act
      state.counter = 100;
      final restored = memento.restore();

      // Assert
      expect(restored.counter, 4);
    });

    test('should_return_independent_copies_when_restored_twice', () {
      // Arrange
      final memento = StateMemento<FakeState>(FakeState(counter: 4));

      // Act
      final first = memento.restore()..counter = 9;
      final second = memento.restore();

      // Assert
      expect(first.counter, 9);
      expect(second.counter, 4);
    });
  });
}
