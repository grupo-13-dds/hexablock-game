import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_outcome.dart';
import 'package:domain/engine/lost.dart';
import 'package:domain/engine/turn_result.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:test/test.dart';

import 'fake_game.dart';
import 'fakes.dart';

void main() {
  group('UndoableGameSession', () {
    test('should_offer_undo_when_the_session_is_created', () {
      // Rule: SOL-01, APP-08.
      // Arrange / Act
      final session = fakeUndoableSession();

      // Assert
      expect(session, isA<IUndoable>());
    });

    test('should_give_the_history_it_records_in_when_read', () {
      // Arrange
      final history =
          CommandHistory<MoveCommand<FakeCell, int, FakeState, IDomainEvent>>();
      final session = fakeUndoableSession(
        history: history,
        matchState: const PlayingState(),
      );

      // Act
      session.playTurn(2);

      // Assert
      expect(session.history, same(history));
      expect(session.history.done.single.move, 2);
    });

    test('should_record_the_move_once_when_the_rules_accept', () {
      // Rule: PAT-11.
      // Arrange
      final history = FakeCommandHistory();
      final session = fakeUndoableSession(
        history: history,
        matchState: const PlayingState(),
      );

      // Act
      final result = session.playTurn(1);

      // Assert
      expect(result.accepted, isTrue);
      expect(history.calls, ['record']);
      expect(session.moves, 1);
    });

    test('should_not_record_the_move_when_the_rules_reject', () {
      // Rule: PAT-11, FIT-10.
      // Arrange
      final history = FakeCommandHistory();
      final session = fakeUndoableSession(
        history: history,
        matchState: const PlayingState(),
      );

      // Act
      final result = session.playTurn(0);

      // Assert
      expect(result.accepted, isFalse);
      expect(history.calls, isEmpty);
      expect(session.moves, 0);
    });

    test('should_record_and_count_the_move_when_its_events_are_announced', () {
      // Rule: PAT-11, FIT-10.
      // Arrange: a listener reads the session as it hears the turn's event.
      final session = fakeUndoableSession()..start();
      final listener = FakeRecordingListener();
      final heard = <String>[];
      listener.onEachEvent = (event) {
        if (event.name == 'FakeEvent') {
          heard.add('canUndo ${session.canUndo}, moves ${session.moves}');
        }
      };
      session.subscribe(listener);

      // Act
      session.play(3);

      // Assert: the move was kept and counted before any of its events.
      expect(heard, ['canUndo true, moves 1']);
    });
  });

  group('UndoableGameSession undo and redo', () {
    test('should_restore_exact_state_and_publish_when_undone', () {
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory())
        ..start()
        ..play(3)
        ..play(2);
      final listener = FakeRecordingListener();
      session.subscribe(listener);

      // Act
      final undone = session.undo().accepted;

      // Assert
      expect(undone, isTrue);
      expect(session.state.counter, 3);
      expect(session.state.score, 3);
      expect(listener.names, [
        'MatchStateChanged',
        'StateRestored',
        'MatchStateChanged',
      ]);
      expect(listener.events.whereType<StateRestored>().single.wasUndo, isTrue);
    });

    test('should_restore_the_move_and_publish_when_redone', () {
      // Rule: PAT-11, APP-08.
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo();
      final listener = FakeRecordingListener();
      session.subscribe(listener);

      // Act
      final redone = session.redo().accepted;

      // Assert
      expect(redone, isTrue);
      expect(session.state.counter, 3);
      expect(session.state.score, 3);
      expect(listener.names, [
        'MatchStateChanged',
        'StateRestored',
        'MatchStateChanged',
      ]);
    });

    test('should_forget_the_redo_when_a_new_move_is_played', () {
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo()
        ..play(1);

      // Act
      final redone = session.redo().accepted;

      // Assert
      expect(redone, isFalse);
      expect(session.state.counter, 1);
    });

    test('should_undo_only_one_move_when_max_depth_is_one', () {
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory.limited(1))
        ..start()
        ..play(3)
        ..play(2);

      // Act
      final first = session.undo().accepted;
      final second = session.undo().accepted;

      // Assert
      expect(first, isTrue);
      expect(second, isFalse);
      expect(session.state.counter, 3);
    });

    test('should_not_record_a_rejected_move_when_history_is_present', () {
      // Arrange
      final history =
          CommandHistory<MoveCommand<FakeCell, int, FakeState, IDomainEvent>>();
      final session = fakeUndoableSession(history: history)
        ..start()
        ..play(0);

      // Act
      final canUndo = session.canUndo;

      // Assert
      expect(canUndo, isFalse);
    });

    test('should_refuse_undo_when_the_match_is_lost', () {
      // Rule: PAT-12.
      // Arrange
      final session =
          fakeUndoableSession(
              history: CommandHistory(),
              state: FakeState(counter: -4),
            )
            ..start()
            ..play(-1);

      // Act
      final result = session.undo();

      // Assert
      expect(result.accepted, isFalse);
      expect(session.phase, MatchPhase.gameOver);
      expect(session.state.counter, -5);
      // The history still has the move; the phase is what refuses it.
      expect(session.canUndo, isTrue);
    });

    test('should_refuse_undo_when_the_match_is_won', () {
      // Rule: PAT-12.
      // Arrange
      final session =
          fakeUndoableSession(
              history: CommandHistory(),
              state: FakeState(counter: 9),
            )
            ..start()
            ..play(1);

      // Act
      final result = session.undo();

      // Assert
      expect(result.accepted, isFalse);
      expect(session.phase, MatchPhase.victory);
      expect(session.state.counter, 10);
      // The history still has the move; the phase is what refuses it.
      expect(session.canUndo, isTrue);
    });

    test('should_reject_undo_when_the_match_is_paused', () {
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory())
        ..start()
        ..play(1)
        ..pause();

      // Act
      final undone = session.undo().accepted;

      // Assert
      expect(undone, isFalse);
      expect(session.state.counter, 1);
    });

    test('should_announce_the_undo_when_it_is_dispatched', () {
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory())
        ..start()
        ..play(3);
      final listener = FakeRecordingListener();
      session.subscribe(listener);

      // Act
      final undone = session.undo().accepted;

      // Assert
      expect(undone, isTrue);
      expect(session.state.counter, 0);
      expect(listener.names, [
        'MatchStateChanged',
        'StateRestored',
        'MatchStateChanged',
      ]);
    });

    test('should_not_run_the_rules_when_a_move_is_redone', () {
      // Rule: PAT-11.
      // Arrange
      final log = <String>[];
      final session =
          fakeUndoableSession(rules: FakeRules(log), history: CommandHistory())
            ..start()
            ..play(3)
            ..undo();
      log.clear();

      // Act
      final redone = session.redo().accepted;

      // Assert: no turn step runs; only the outcome is evaluated again.
      expect(redone, isTrue);
      expect(log, ['evaluate']);
    });

    test('should_restore_the_state_and_the_next_draw_when_undo_is_redone', () {
      // Rule: PAT-11, APP-08.
      // Arrange: the rules draw one number from the state's generator on
      // every move; a generator with the same seed gives the expected draws.
      final session =
          fakeUndoableSession(
              state: FakeState(random: SeededRandom(1)),
              history: CommandHistory(),
            )
            ..start()
            ..play(3);
      final played = session.copyState();
      final expected = SeededRandom(1)..nextInt(1000);
      session.undo();

      // Act
      session.redo();

      // Assert
      expect(session.state.counter, played.counter);
      expect(session.state.score, played.score);
      expect(session.copyState().random.nextInt(1000), expected.nextInt(1000));
    });

    test('should_redo_when_a_rejected_move_follows_an_undo', () {
      // Rule: APP-08.
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo()
        ..play(0);

      // Act
      final redone = session.redo().accepted;

      // Assert
      expect(redone, isTrue);
      expect(session.state.counter, 3);
    });

    test('should_add_the_points_once_when_a_move_is_redone', () {
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo();

      // Act
      session.redo();

      // Assert
      expect(session.state.score, 3);
    });
  });
  group('UndoableGameSession re-entrancy', () {
    test('should_reject_a_nested_play_and_keep_the_redo_when_redoing', () {
      // Rule: APP-08.
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo();
      final listener = FakeRecordingListener();
      bool? nested;
      listener.onEachEvent = (event) {
        if (event.name == 'StateRestored') {
          nested = session.play(5).accepted;
        }
      };
      session.subscribe(listener);

      // Act
      final redone = session.redo().accepted;

      // Assert
      expect(redone, isTrue);
      expect(nested, isFalse);
      expect(session.state.counter, 3);
      expect(listener.names, [
        'MatchStateChanged',
        'StateRestored',
        'MatchStateChanged',
      ]);
      expect(session.canRedo, isFalse);
      expect(session.undo().accepted, isTrue);
      expect(session.state.counter, 0);
    });

    test(
      'should_reject_nested_undo_and_redo_without_event_when_publishing',
      () {
        // Arrange
        final session = fakeUndoableSession(history: CommandHistory())
          ..start()
          ..play(3)
          ..play(2);
        final listener = FakeRecordingListener();
        final nested = <bool>[];
        listener.onEachEvent = (event) {
          nested
            ..add(session.undo().accepted)
            ..add(session.redo().accepted);
        };
        session.subscribe(listener);

        // Act
        session.play(1);

        // Assert
        expect(nested, List.filled(8, false));
        expect(listener.names, [
          'MatchStateChanged',
          'FakeEvent',
          'PointsScored',
          'MatchStateChanged',
        ]);
        expect(session.state.counter, 6);
      },
    );

    test(
      'should_evaluate_the_restored_state_and_end_the_match_when_redo_is_late',
      () {
        // Rule: PAT-11.
        // Arrange
        final clock = FakeClock();
        final history =
            CommandHistory<
              MoveCommand<FakeCell, int, FakeState, IDomainEvent>
            >();
        final session = fakeUndoableSession(
          rules: _FakeExpiringRules(
            FakeRules(),
            clock,
            const Duration(seconds: 10),
          ),
          history: history,
          clock: clock,
        )..start();
        session
          ..play(3)
          ..undo();
        final listener = FakeRecordingListener();
        session.subscribe(listener);
        clock.time = const Duration(seconds: 11);

        // Act
        final redone = session.redo().accepted;

        // Assert: the rules evaluate the restored state; they play no turn.
        expect(redone, isTrue);
        expect(listener.names, [
          'MatchStateChanged',
          'StateRestored',
          'MatchLost',
          'MatchStateChanged',
        ]);
        expect(session.phase, MatchPhase.gameOver);
        expect(history.canRedo, isFalse);
        expect(session.state.counter, 3);
      },
    );
  });
  group('UndoableGameSession move counter and clock', () {
    test('should_keep_the_count_when_moves_are_undone_and_redone', () {
      // Rule: FIT-10.
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory())
        ..start()
        ..play(3)
        ..play(2);

      // Act
      session
        ..undo()
        ..undo();
      final afterUndo = session.moves;
      session
        ..redo()
        ..redo();

      // Assert
      expect(afterUndo, 2);
      expect(session.moves, 2);
    });

    test('should_add_one_when_a_move_is_played_after_an_undo', () {
      // Rule: FIT-10.
      // Arrange
      final session = fakeUndoableSession(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo();

      // Act
      session.play(2);

      // Assert
      expect(session.moves, 2);
    });

    test('should_keep_the_time_running_when_a_move_is_undone_and_redone', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final session = fakeUndoableSession(
        clock: clock,
        history: CommandHistory(),
      )..start();
      clock.time = const Duration(seconds: 5);
      session.play(3);
      clock.time = const Duration(seconds: 8);

      // Act
      session
        ..undo()
        ..redo();
      clock.time = const Duration(seconds: 10);

      // Assert
      expect(session.elapsed, const Duration(seconds: 10));
    });
  });
}

/// Test-only rules that refuse every move once [_clock] passes [_limit], and
/// report the match as lost; until then they play as [_inner]. They drive the
/// engine through a refused turn that ends the match, a path no current
/// variant takes.
final class _FakeExpiringRules
    implements IGameRules<FakeCell, int, FakeState, IDomainEvent> {
  _FakeExpiringRules(this._inner, this._clock, this._limit);

  final IGameRules<FakeCell, int, FakeState, IDomainEvent> _inner;
  final FakeClock _clock;
  final Duration _limit;

  bool get _expired => _clock.now() >= _limit;

  @override
  ActionResult validate(FakeState state, int move) =>
      _inner.validate(state, move);

  @override
  TurnResult<FakeState, IDomainEvent> takeTurn(FakeState state, int move) {
    // The turn is taken in full (drawing what it draws), then refused when
    // the time is up, so a test can see that a refused turn's draws are
    // rewound.
    final result = _inner.takeTurn(state, move);
    return _expired
        ? TurnResult<FakeState, IDomainEvent>.rejected(
            'expired',
            state: state,
            outcome: const Lost(),
          )
        : result;
  }

  @override
  IOutcome evaluate(FakeState state) =>
      _expired ? const Lost() : _inner.evaluate(state);

  @override
  GameResult conclude(FakeState state, Duration elapsed, {required bool won}) =>
      _inner.conclude(state, elapsed, won: won);
}
