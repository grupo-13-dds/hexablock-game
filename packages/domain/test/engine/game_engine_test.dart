import 'package:domain/capabilities/i_move_counted.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/events/i_domain_event_publisher.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_match_context.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/engine/still_playing.dart';
import 'package:domain/engine/turn_result.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

/// An engine for the fake game that starts from [state].
GameEngine<FakeCell, int, FakeState, IDomainEvent> _engine({
  FakeState? state,
}) => GameEngine<FakeCell, int, FakeState, IDomainEvent>(
  FakeRules(),
  state ?? FakeState(),
);

void main() {
  group('GameEngine', () {
    test('should_own_only_the_board_when_created', () {
      // Rule: SOL-01.
      // Arrange / Act
      final engine = _engine();

      // Assert: the match (phase, listeners, clock, count) is the session's.
      expect(engine, isNot(isA<IMatchContext<FakeCell, int, FakeState>>()));
      expect(engine, isNot(isA<IDomainEventPublisher>()));
      expect(engine, isNot(isA<IMoveCounted>()));
      expect(engine, isNot(isA<ITimed>()));
    });

    test('should_make_the_turn_state_the_state_when_a_turn_is_committed', () {
      // Rule: PAT-11.
      // Arrange
      final engine = _engine();

      // Act
      engine.commit(
        TurnResult<FakeState, IDomainEvent>.accepted(
          state: FakeState(counter: 5),
          outcome: const StillPlaying(),
        ),
      );

      // Assert
      expect(engine.state.counter, 5);
    });

    test('should_return_a_copy_when_the_state_is_copied', () {
      // Rule: PAT-04.
      // Arrange
      final engine = _engine();

      // Act
      engine.copyState().counter = 99;

      // Assert
      expect(engine.state.counter, 0);
    });

    test(
      'should_not_change_the_initial_state_object_when_moves_are_played',
      () {
        // Arrange
        final initial = FakeState();
        final engine = _engine(state: initial);

        // Act
        MoveCommand<FakeCell, int, FakeState, IDomainEvent>(
          engine,
          4,
        ).execute();

        // Assert
        expect(engine.state.counter, 4);
        expect(initial.counter, 0);
      },
    );
  });

  group('MoveCommand', () {
    test(
      'should_commit_and_restore_through_the_engine_when_run_and_undone',
      () {
        // Rule: PAT-11.
        // Arrange
        final engine = _engine();
        final command = MoveCommand<FakeCell, int, FakeState, IDomainEvent>(
          engine,
          3,
        );

        // Act
        command.execute();
        final played = engine.state.counter;
        command.undo();
        final undone = engine.state.counter;
        command.redo();

        // Assert
        expect([played, undone, engine.state.counter], [3, 0, 3]);
      },
    );

    test('should_throw_a_state_error_when_undone_before_it_was_played', () {
      // Arrange
      final command = MoveCommand<FakeCell, int, FakeState, IDomainEvent>(
        _engine(),
        3,
      );

      // Act
      void undo() => command.undo();

      // Assert
      expect(undo, throwsStateError);
    });

    test('should_throw_a_state_error_when_redone_before_it_was_played', () {
      // Arrange
      final command = MoveCommand<FakeCell, int, FakeState, IDomainEvent>(
        _engine(),
        3,
      );

      // Act
      void redo() => command.redo();

      // Assert
      expect(redo, throwsStateError);
    });

    test('should_give_its_move_and_both_saved_points_when_played', () {
      // Arrange
      final engine = _engine();
      final command = MoveCommand<FakeCell, int, FakeState, IDomainEvent>(
        engine,
        3,
      );

      // Act
      command.execute();

      // Assert
      final opener = _engine();
      expect(command.move, 3);
      expect((opener..restore(command.before)).state.counter, 0);
      expect((opener..restore(command.after)).state.counter, 3);
    });

    test('should_throw_a_state_error_when_a_saved_point_is_read_unplayed', () {
      // Arrange
      final command = MoveCommand<FakeCell, int, FakeState, IDomainEvent>(
        _engine(),
        3,
      );

      // Act
      void read() => command.before;

      // Assert
      expect(read, throwsStateError);
    });

    test('should_undo_and_redo_without_running_when_made_already_done', () {
      // Rule: PAT-11.
      // Arrange
      final engine = _engine(state: FakeState(counter: 5));
      final before = _engine().capture();
      final after = _engine(state: FakeState(counter: 5)).capture();
      final command = MoveCommand<FakeCell, int, FakeState, IDomainEvent>.done(
        engine,
        5,
        before: before,
        after: after,
      );

      // Act
      command.undo();
      final undone = engine.state.counter;
      command.redo();

      // Assert
      expect([undone, engine.state.counter], [0, 5]);
    });
  });

  group('GameEngine snapshots', () {
    test('should_restore_the_captured_state_when_the_live_state_changed', () {
      // Rule: PAT-04.
      // Arrange
      final engine = _engine(state: FakeState(counter: 4));
      final memento = engine.capture();
      engine.state.counter = 100;

      // Act
      engine.restore(memento);

      // Assert
      expect(engine.state.counter, 4);
    });

    test('should_rewind_the_generator_when_a_snapshot_is_restored', () {
      // Rule: PAT-04.
      // Arrange: a draw made after the snapshot moves the state's generator.
      final engine = _engine(state: FakeState(random: SeededRandom(1)));
      final memento = engine.capture();
      final first = engine.state.random.nextInt(1000);

      // Act
      engine.restore(memento);

      // Assert
      expect(engine.state.random.nextInt(1000), first);
    });

    test(
      'should_give_independent_states_when_a_snapshot_is_restored_twice',
      () {
        // Rule: PAT-04.
        // Arrange
        final engine = _engine(state: FakeState(counter: 4));
        final memento = engine.capture();
        engine.restore(memento);
        engine.state.counter = 9;

        // Act
        engine.restore(memento);

        // Assert
        expect(engine.state.counter, 4);
      },
    );
  });
}
