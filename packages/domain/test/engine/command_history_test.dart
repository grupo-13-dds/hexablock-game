import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/commands/i_command.dart';
import 'package:test/test.dart';

final class _FakeCommand implements ICommand<String> {
  _FakeCommand(this.log, this.name);
  final List<String> log;
  final String name;

  @override
  String execute() {
    log.add('do $name');
    return name;
  }

  @override
  void undo() => log.add('undo $name');

  @override
  void redo() => log.add('redo $name');
}

void main() {
  group('CommandHistory', () {
    test('should_keep_the_command_when_it_is_recorded', () {
      // Rule: PAT-11.
      // Arrange
      final history = CommandHistory();

      // Act
      history.record(_FakeCommand([], 'a'));

      // Assert
      expect(history.canUndo, isTrue);
    });

    test('should_undo_in_reverse_order_when_undone_twice', () {
      // Arrange
      final log = <String>[];
      final history = CommandHistory()
        ..record(_FakeCommand(log, 'a'))
        ..record(_FakeCommand(log, 'b'));
      log.clear();

      // Act
      history
        ..undo()
        ..undo();

      // Assert
      expect(log, ['undo b', 'undo a']);
    });

    test('should_redo_the_command_without_executing_it_when_redone', () {
      // Rule: PAT-11, APP-08.
      // Arrange
      final log = <String>[];
      final history = CommandHistory()..record(_FakeCommand(log, 'a'));
      history.undo();
      log.clear();

      // Act
      final redone = history.redo();

      // Assert
      expect(redone, isTrue);
      expect(log, ['redo a']);
      expect(history.canRedo, isFalse);
      expect(history.canUndo, isTrue);
    });

    test('should_clear_redo_when_a_new_command_is_recorded', () {
      // Arrange
      final history = CommandHistory()..record(_FakeCommand([], 'a'));
      history.undo();

      // Act
      history.record(_FakeCommand([], 'b'));

      // Assert
      expect(history.canRedo, isFalse);
    });

    test('should_drop_the_oldest_when_depth_is_exceeded', () {
      // Arrange
      final log = <String>[];
      final history = CommandHistory(maxDepth: 2)
        ..record(_FakeCommand(log, 'a'))
        ..record(_FakeCommand(log, 'b'))
        ..record(_FakeCommand(log, 'c'));
      log.clear();

      // Act
      final results = [history.undo(), history.undo(), history.undo()];

      // Assert
      expect(results, [true, true, false]);
      expect(log, ['undo c', 'undo b']);
    });

    test('should_redo_the_one_kept_command_when_max_depth_is_one', () {
      // Rule: MRG-10.
      // Arrange
      final log = <String>[];
      final history = CommandHistory(maxDepth: 1)
        ..record(_FakeCommand(log, 'a'))
        ..record(_FakeCommand(log, 'b'))
        ..undo();
      log.clear();

      // Act
      final redone = history.redo();

      // Assert
      expect(redone, isTrue);
      expect(log, ['redo b']);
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
      expect(history.redo(), isFalse);
    });
  });
}
