import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/commands/i_command.dart';
import 'package:test/test.dart';

final class _FakeCommand implements ICommand {
  _FakeCommand(this.log, this.name, {this.works = true, this.onExecute});
  final List<String> log;
  final String name;
  final bool works;
  final void Function()? onExecute;

  @override
  bool execute() {
    log.add('do $name');
    onExecute?.call();
    return works;
  }

  @override
  void undo() => log.add('undo $name');

  @override
  void redo() => log.add('redo $name');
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

    test(
      'should_not_keep_nor_count_the_command_when_execute_returns_false',
      () {
        // Rule: FIT-10.
        // Arrange
        final history = CommandHistory();

        // Act
        final ran = history.run(_FakeCommand([], 'a', works: false));

        // Assert
        expect(ran, isFalse);
        expect(history.canUndo, isFalse);
        expect(history.moves, 0);
      },
    );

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

    test('should_redo_the_command_without_executing_it_when_redone', () {
      // Rule: PAT-11, APP-08.
      // Arrange
      final log = <String>[];
      final history = CommandHistory()..run(_FakeCommand(log, 'a'));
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

    test('should_clear_redo_when_a_new_command_runs', () {
      // Arrange
      final history = CommandHistory()..run(_FakeCommand([], 'a'));
      history.undo();

      // Act
      history.run(_FakeCommand([], 'b'));

      // Assert
      expect(history.canRedo, isFalse);
    });

    test('should_keep_the_redo_when_a_rejected_command_runs', () {
      // Rule: FIT-09, MRG-10.
      // Arrange
      final history = CommandHistory()..run(_FakeCommand([], 'a'));
      history.undo();

      // Act
      history.run(_FakeCommand([], 'b', works: false));

      // Assert
      expect(history.canRedo, isTrue);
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

    test('should_redo_the_one_kept_command_when_max_depth_is_one', () {
      // Rule: MRG-10.
      // Arrange
      final log = <String>[];
      final history = CommandHistory(maxDepth: 1)
        ..run(_FakeCommand(log, 'a'))
        ..run(_FakeCommand(log, 'b'))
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

  group('CommandHistory move count', () {
    test('should_count_a_move_when_a_command_takes_effect', () {
      // Rule: FIT-10.
      // Arrange
      final history = CommandHistory();

      // Act
      history
        ..run(_FakeCommand([], 'a'))
        ..run(_FakeCommand([], 'b'));

      // Assert
      expect(history.moves, 2);
    });

    test('should_keep_the_count_when_moves_are_undone_and_redone', () {
      // Rule: FIT-10.
      // Arrange
      final history = CommandHistory()
        ..run(_FakeCommand([], 'a'))
        ..run(_FakeCommand([], 'b'));

      // Act
      history
        ..undo()
        ..undo();
      final afterUndo = history.moves;
      history
        ..redo()
        ..redo();

      // Assert
      expect(afterUndo, 2);
      expect(history.moves, 2);
    });

    test('should_add_one_when_a_move_is_run_after_an_undo', () {
      // Rule: FIT-10.
      // Arrange
      final history = CommandHistory()
        ..run(_FakeCommand([], 'a'))
        ..undo();

      // Act
      history.run(_FakeCommand([], 'b'));

      // Assert
      expect(history.moves, 2);
    });

    test('should_not_count_a_move_when_the_command_throws', () {
      // Rule: FIT-10.
      // Arrange
      final history = CommandHistory()..run(_FakeCommand([], 'a'));

      // Act
      void run() => history.run(
        _FakeCommand([], 'b', onExecute: () => throw StateError('broken')),
      );

      // Assert
      expect(run, throwsStateError);
      expect(history.moves, 1);
    });

    test(
      'should_not_count_a_rejected_move_when_it_follows_an_accepted_one',
      () {
        // Rule: FIT-10.
        // Arrange
        final history = CommandHistory()..run(_FakeCommand([], 'a'));

        // Act
        history.run(_FakeCommand([], 'b', works: false));

        // Assert
        expect(history.moves, 1);
      },
    );

    test('should_include_the_running_command_when_it_reads_the_count', () {
      // Rule: FIT-10.
      // Arrange
      final history = CommandHistory();
      int? seen;

      // Act
      history.run(_FakeCommand([], 'a', onExecute: () => seen = history.moves));

      // Assert
      expect(seen, 1);
    });
  });
}
