import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/commands/i_command_history.dart';
import 'package:domain/engine/commands/no_history.dart';
import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/decorators/bonus_multiplier_scoring.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_listener_error_sink.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/engine/turn_result.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/points_scored.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/engine/states/match_actions.dart';
import 'package:domain/engine/turn_template.dart';
import 'package:domain/engine/validation.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/shared/i_scoring_policy.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

/// An engine for the fake game, assembled from its parts: [rules] make the
/// rules from the engine's generator (plain [FakeRules] by default), [state]
/// is the start state, [history] the history ([NoHistory] by default),
/// [clock] times the match, and [listenerErrors] takes the listeners' errors
/// (by default a sink that fails the test when it gets one).
GameEngine<FakeCell, int, FakeState> _engine({
  ICommandHistory history = const NoHistory(),
  FakeState? state,
  FakeClock? clock,
  IListenerErrorSink? listenerErrors,
  IGameRules<FakeCell, int, FakeState> Function(IRandomSource random)? rules,
}) {
  final random = SeededRandom(1);
  return GameEngine<FakeCell, int, FakeState>(
    rules?.call(random) ?? FakeRules(),
    state ?? FakeState(),
    random: random,
    moveCounter: MoveCounter(),
    timer: MatchTimer(clock ?? FakeClock()),
    history: history,
    listenerErrors: listenerErrors ?? FakeListenerErrorSink.expectingNone(),
    initial: const MenuState(),
  );
}

/// A sink that breaks its contract: it throws on every report.
final class _FakeThrowingErrorSink implements IListenerErrorSink {
  const _FakeThrowingErrorSink();

  @override
  void report(Object error, StackTrace trace, IDomainEvent event) =>
      throw StateError('sink failed');
}

/// Test-only rules that refuse every move once [_clock] passes [_limit], and
/// report the match as lost; until then they play as [_inner]. They drive the
/// engine through a refused turn that ends the match, a path no current
/// variant takes.
final class _FakeExpiringRules implements IGameRules<FakeCell, int, FakeState> {
  _FakeExpiringRules(this._inner, this._clock, this._limit);

  final IGameRules<FakeCell, int, FakeState> _inner;
  final FakeClock _clock;
  final Duration _limit;

  bool get _expired => _clock.now() >= _limit;

  @override
  Validation validate(FakeState state, int move) =>
      _inner.validate(state, move);

  @override
  TurnResult<FakeState> takeTurn(FakeState state, int move) {
    // The turn is taken in full (drawing what it draws), then refused when
    // the time is up, so a test can see that a refused turn's draws are
    // rewound.
    final result = _inner.takeTurn(state, move);
    return _expired
        ? TurnResult<FakeState>.rejected(
            'expired',
            state: state,
            outcome: Outcome.lost,
          )
        : result;
  }

  @override
  Outcome evaluate(FakeState state) =>
      _expired ? Outcome.lost : _inner.evaluate(state);
}

/// Test-only rules that add each move to the counter and win once the score
/// reaches [_target], scoring with the policy they are given.
final class _FakeScoreTargetRules
    extends TurnTemplate<FakeCell, int, FakeState> {
  _FakeScoreTargetRules(super.scoring, this._target);

  final int _target;

  @override
  Validation validate(FakeState state, int move) => const Validation.accepted();

  @override
  void apply(FakeState state, int move, List<IDomainEvent> events) {
    state.counter += move;
  }

  @override
  Outcome evaluate(FakeState state) =>
      state.score >= _target ? Outcome.won : Outcome.playing;
}

/// Earns a fixed number of points on every turn.
final class _FakeFixedScoring implements IScoringPolicy<FakeState> {
  const _FakeFixedScoring(this._points);

  final int _points;

  @override
  int pointsFor(FakeState before, FakeState after, List<IDomainEvent> events) =>
      _points;
}

void main() {
  group('GameEngine states', () {
    test('should_play_a_whole_match_when_the_cell_type_is_a_fake', () {
      // Rule: TST-02.
      // Arrange: the fake cell and fake game; no variant is built or
      // imported, so the engine depends on none.
      final engine = _engine()..dispatch(const StartMatch());

      // Act
      final results = [
        engine.dispatch(const PlayMove(4)),
        engine.dispatch(const PlayMove(6)),
      ];

      // Assert
      expect([for (final r in results) r.accepted], [true, true]);
      expect(engine.phase, MatchPhase.victory);
      expect(engine.moves, 2);
      expect(engine.copyState().score, 10);
      expect(engine.copyState().board.at(HexCoord.origin), isA<FakeCell>());
    });

    test('should_be_in_menu_state_when_created', () {
      // Arrange / Act
      final engine = _engine();

      // Assert
      expect(engine.phase, MatchPhase.menu);
    });

    test('should_move_to_playing_and_announce_when_started', () {
      // Arrange
      final engine = _engine();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.dispatch(const StartMatch());

      // Assert
      expect(engine.phase, MatchPhase.playing);
      expect(listener.names, ['MatchStateChanged', 'MatchStarted']);
    });

    test('should_reject_the_move_when_match_has_not_started', () {
      // Arrange
      final engine = _engine();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final played = engine.dispatch(PlayMove(1)).accepted;

      // Assert
      expect(played, isFalse);
      expect(engine.state.counter, 0);
      expect(listener.events.single, isA<MoveRejected>());
    });

    test('should_reject_a_second_start_when_already_playing', () {
      // Arrange
      final engine = _engine()..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.dispatch(const StartMatch());

      // Assert
      expect(listener.names, ['MoveRejected']);
      expect(engine.phase, MatchPhase.playing);
    });

    test('should_move_to_victory_and_announce_when_outcome_is_won', () {
      // Arrange
      final engine = _engine(state: FakeState(counter: 8))
        ..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final played = engine.dispatch(PlayMove(2)).accepted;

      // Assert
      expect(played, isTrue);
      expect(engine.phase, MatchPhase.victory);
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchWon',
      ]);
    });

    test('should_move_to_game_over_and_announce_when_outcome_is_lost', () {
      // Arrange
      final engine = _engine(state: FakeState(counter: -4))
        ..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.dispatch(PlayMove(-1));

      // Assert
      expect(engine.phase, MatchPhase.gameOver);
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchLost',
      ]);
    });

    test('should_pause_and_resume_with_announcements_when_requested', () {
      // Arrange
      final engine = _engine()..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.dispatch(const PauseMatch());
      final pausedName = engine.phase;
      engine.dispatch(const ResumeMatch());

      // Assert
      expect(pausedName, MatchPhase.paused);
      expect(engine.phase, MatchPhase.playing);
      expect(listener.names, [
        'MatchStateChanged',
        'MatchPaused',
        'MatchStateChanged',
        'MatchResumed',
      ]);
    });

    test('should_reject_resume_when_the_match_is_not_paused', () {
      // Arrange
      final engine = _engine()..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.dispatch(const ResumeMatch());

      // Assert
      expect(listener.names, ['MoveRejected']);
    });

    test(
      'should_reject_a_nested_play_without_a_second_rejection_when_listener_replays',
      () {
        // Arrange
        final engine = _engine()..dispatch(const StartMatch());
        final listener = FakeRecordingListener();
        final seenStates = <MatchPhase>[];
        bool? nestedResult;
        var replayed = false;
        listener.onEachEvent = (event) {
          if (event.name == 'FakeEvent' && !replayed) {
            replayed = true;
            seenStates.add(engine.phase);
            nestedResult = engine.dispatch(PlayMove(5)).accepted;
          }
        };
        engine.subscribe(listener);

        // Act
        final played = engine.dispatch(PlayMove(1)).accepted;

        // Assert
        expect(seenStates, [MatchPhase.playing]);
        expect(nestedResult, isFalse);
        expect(played, isTrue);
        expect(engine.state.counter, 1);
        expect(engine.phase, MatchPhase.playing);
        expect(listener.names, [
          'MatchStateChanged',
          'MatchStateChanged',
          'FakeEvent',
          'PointsScored',
        ]);
      },
    );
  });

  group('GameEngine re-entrancy and failures', () {
    test('should_reject_a_nested_play_and_keep_the_redo_when_redoing', () {
      // Rule: APP-08.
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(3))
        ..dispatch(const UndoMove());
      final listener = FakeRecordingListener();
      bool? nested;
      listener.onEachEvent = (event) {
        if (event.name == 'StateRestored') {
          nested = engine.dispatch(PlayMove(5)).accepted;
        }
      };
      engine.subscribe(listener);

      // Act
      final redone = engine.dispatch(const RedoMove()).accepted;

      // Assert
      expect(redone, isTrue);
      expect(nested, isFalse);
      expect(engine.state.counter, 3);
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'StateRestored',
      ]);
      expect(engine.canRedo, isFalse);
      expect(engine.dispatch(const UndoMove()).accepted, isTrue);
      expect(engine.state.counter, 0);
    });

    test(
      'should_reject_nested_undo_and_redo_without_event_when_publishing',
      () {
        // Arrange
        final engine = _engine(history: CommandHistory())
          ..dispatch(const StartMatch())
          ..dispatch(PlayMove(3))
          ..dispatch(PlayMove(2));
        final listener = FakeRecordingListener();
        final nested = <bool>[];
        listener.onEachEvent = (event) {
          nested
            ..add(engine.dispatch(const UndoMove()).accepted)
            ..add(engine.dispatch(const RedoMove()).accepted);
        };
        engine.subscribe(listener);

        // Act
        engine.dispatch(PlayMove(1));

        // Assert
        expect(nested, List.filled(8, false));
        expect(listener.names, [
          'MatchStateChanged',
          'MatchStateChanged',
          'FakeEvent',
          'PointsScored',
        ]);
        expect(engine.state.counter, 6);
      },
    );

    test(
      'should_evaluate_the_restored_state_and_end_the_match_when_redo_is_late',
      () {
        // Rule: PAT-11.
        // Arrange
        final clock = FakeClock();
        final history = CommandHistory();
        final engine = _engine(
          rules: (_) => _FakeExpiringRules(
            FakeRules(),
            clock,
            const Duration(seconds: 10),
          ),
          history: history,
          clock: clock,
        )..dispatch(const StartMatch());
        engine
          ..dispatch(PlayMove(3))
          ..dispatch(const UndoMove());
        final listener = FakeRecordingListener();
        engine.subscribe(listener);
        clock.time = const Duration(seconds: 11);

        // Act
        final redone = engine.dispatch(const RedoMove()).accepted;

        // Assert: the rules evaluate the restored state; they play no turn.
        expect(redone, isTrue);
        expect(listener.names, [
          'MatchStateChanged',
          'MatchStateChanged',
          'StateRestored',
          'MatchLost',
        ]);
        expect(engine.phase, MatchPhase.gameOver);
        expect(history.canRedo, isFalse);
        expect(engine.state.counter, 3);
      },
    );

    test('should_return_the_rejection_when_resolving_refuses_the_move', () {
      // Rule: PAT-12.
      // Arrange: the rules validate the move, then refuse the turn once the
      // time is up, so the refusal happens inside resolving.
      final clock = FakeClock();
      final engine = _engine(
        rules: (_) =>
            _FakeExpiringRules(FakeRules(), clock, const Duration(seconds: 10)),
        clock: clock,
      )..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);
      clock.time = const Duration(seconds: 11);

      // Act
      final result = engine.dispatch(const PlayMove(1));

      // Assert: the result of the last transition, not of the hand-over.
      expect(result.accepted, isFalse);
      expect(result.reason, 'expired');
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'MoveRejected',
      ]);
      expect(engine.phase, MatchPhase.playing);
    });

    test('should_keep_the_move_and_the_victory_when_a_listener_throws', () {
      // Rule: PAT-10.
      // Arrange
      final history = CommandHistory();
      final errors = FakeListenerErrorSink();
      final engine = _engine(
        history: history,
        state: FakeState(counter: 9),
        listenerErrors: errors,
      )..dispatch(const StartMatch());
      final listener = FakeRecordingListener()
        ..onEachEvent = (event) => throw StateError('listener failed');
      engine.subscribe(listener);

      // Act
      final played = engine.dispatch(PlayMove(1)).accepted;

      // Assert: the error is reported, never thrown at the caller.
      expect(played, isTrue);
      expect(errors.errors, everyElement(isStateError));
      expect(errors.errors, hasLength(listener.events.length));
      expect(engine.state.counter, 10);
      expect(engine.phase, MatchPhase.victory);
      expect(history.canUndo, isTrue);
    });

    test('should_accept_new_actions_when_a_listener_threw_before', () {
      // Rule: PAT-10.
      // Arrange
      final engine = _engine(listenerErrors: FakeListenerErrorSink())
        ..dispatch(const StartMatch());
      final listener = FakeRecordingListener()
        ..onEachEvent = (event) => throw StateError('listener failed');
      engine
        ..subscribe(listener)
        ..dispatch(PlayMove(2))
        ..unsubscribe(listener);

      // Act
      final played = engine.dispatch(PlayMove(1)).accepted;

      // Assert
      expect(played, isTrue);
      expect(engine.state.counter, 3);
    });

    test('should_not_recurse_when_a_listener_plays_on_every_rejection', () {
      // Arrange
      final engine = _engine()..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      final nested = <bool>[];
      listener.onEachEvent = (event) {
        if (event.name == 'MoveRejected') {
          nested.add(engine.dispatch(PlayMove(0)).accepted);
        }
      };
      engine.subscribe(listener);

      // Act
      final played = engine.dispatch(PlayMove(0)).accepted;

      // Assert
      expect(played, isFalse);
      expect(nested, [false]);
      // The rules check the move once, in resolving; the match goes back.
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'MoveRejected',
      ]);
      expect(engine.phase, MatchPhase.playing);
    });
  });

  group('GameEngine moves', () {
    test('should_apply_the_move_and_publish_rule_events_when_accepted', () {
      // Arrange
      final engine = _engine()..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final played = engine.dispatch(PlayMove(3)).accepted;

      // Assert
      expect(played, isTrue);
      expect(engine.state.counter, 3);
      expect(engine.state.score, 3);
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
      ]);
    });

    test('should_keep_state_and_publish_rejection_when_move_is_invalid', () {
      // Arrange
      final engine = _engine(state: FakeState(counter: 2))
        ..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final played = engine.dispatch(PlayMove(0)).accepted;

      // Assert
      expect(played, isFalse);
      expect(engine.state.counter, 2);
      // The rules check the move once, in resolving; the match goes back.
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'MoveRejected',
      ]);
      expect(engine.phase, MatchPhase.playing);
      expect(
        listener.events.whereType<MoveRejected>().single.reason,
        'zero is not a move',
      );
      expect(engine.phase, MatchPhase.playing);
    });

    test('should_return_a_copy_when_the_state_is_copied', () {
      // Rule: PAT-04.
      // Arrange
      final engine = _engine()..dispatch(const StartMatch());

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
        final engine = _engine(state: initial)..dispatch(const StartMatch());

        // Act
        engine.dispatch(PlayMove(4));

        // Assert
        expect(initial.counter, 0);
      },
    );
  });

  group('GameEngine listeners', () {
    test('should_deliver_events_in_order_to_every_listener_when_playing', () {
      // Arrange
      final engine = _engine();
      final a = FakeRecordingListener();
      final b = FakeRecordingListener();
      engine
        ..subscribe(a)
        ..subscribe(b);

      // Act
      engine
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(1))
        ..dispatch(const PauseMatch());

      // Assert
      expect(a.names, [
        'MatchStateChanged',
        'MatchStarted',
        'MatchStateChanged',
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchStateChanged',
        'MatchPaused',
      ]);
      expect(b.names, a.names);
    });

    test('should_stop_delivering_events_when_listener_unsubscribes', () {
      // Arrange
      final engine = _engine();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);
      engine.dispatch(const StartMatch());

      // Act
      engine.unsubscribe(listener);
      engine.dispatch(PlayMove(1));

      // Assert
      expect(listener.names, ['MatchStateChanged', 'MatchStarted']);
    });

    test('should_deliver_once_when_listener_subscribes_twice', () {
      // Arrange
      final engine = _engine();
      final listener = FakeRecordingListener();
      engine
        ..subscribe(listener)
        ..subscribe(listener);

      // Act
      engine.dispatch(const StartMatch());

      // Assert
      expect(listener.names, ['MatchStateChanged', 'MatchStarted']);
    });
  });

  group('GameEngine undo and redo', () {
    test('should_refuse_undo_when_there_is_no_history', () {
      // Rule: LIN-10.
      // Arrange
      final engine = _engine()
        ..dispatch(const StartMatch())
        ..dispatch(const PlayMove(1));

      // Act
      final result = engine.dispatch(const UndoMove());

      // Assert: a move was played, but the default NoHistory keeps nothing,
      // so the undo is refused as "no move to undo" and the move stays
      expect(engine.canUndo, isFalse);
      expect(result.accepted, isFalse);
      expect(engine.phase, MatchPhase.playing);
      expect(engine.state.counter, 1);
    });

    test('should_restore_exact_state_and_publish_when_undone', () {
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(3))
        ..dispatch(PlayMove(2));
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final undone = engine.dispatch(const UndoMove()).accepted;

      // Assert
      expect(undone, isTrue);
      expect(engine.state.counter, 3);
      expect(engine.state.score, 3);
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'StateRestored',
      ]);
      expect(listener.events.whereType<StateRestored>().single.wasUndo, isTrue);
    });

    test('should_restore_the_move_and_publish_when_redone', () {
      // Rule: PAT-11, APP-08.
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(3))
        ..dispatch(const UndoMove());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final redone = engine.dispatch(const RedoMove()).accepted;

      // Assert
      expect(redone, isTrue);
      expect(engine.state.counter, 3);
      expect(engine.state.score, 3);
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'StateRestored',
      ]);
    });

    test('should_forget_the_redo_when_a_new_move_is_played', () {
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(3))
        ..dispatch(const UndoMove())
        ..dispatch(PlayMove(1));

      // Act
      final redone = engine.dispatch(const RedoMove()).accepted;

      // Assert
      expect(redone, isFalse);
      expect(engine.state.counter, 1);
    });

    test('should_undo_only_one_move_when_max_depth_is_one', () {
      // Arrange
      final engine = _engine(history: CommandHistory.limited(1))
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(3))
        ..dispatch(PlayMove(2));

      // Act
      final first = engine.dispatch(const UndoMove()).accepted;
      final second = engine.dispatch(const UndoMove()).accepted;

      // Assert
      expect(first, isTrue);
      expect(second, isFalse);
      expect(engine.state.counter, 3);
    });

    test('should_not_record_a_rejected_move_when_history_is_present', () {
      // Arrange
      final history = CommandHistory();
      final engine = _engine(history: history)
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(0));

      // Act
      final canUndo = engine.canUndo;

      // Assert
      expect(canUndo, isFalse);
    });

    test('should_refuse_undo_when_the_match_is_lost', () {
      // Rule: PAT-12.
      // Arrange
      final engine =
          _engine(history: CommandHistory(), state: FakeState(counter: -4))
            ..dispatch(const StartMatch())
            ..dispatch(PlayMove(-1));

      // Act
      final result = engine.dispatch(const UndoMove());

      // Assert
      expect(result.accepted, isFalse);
      expect(engine.phase, MatchPhase.gameOver);
      expect(engine.state.counter, -5);
      // The history still has the move; the phase is what refuses it.
      expect(engine.canUndo, isTrue);
    });

    test('should_refuse_undo_when_the_match_is_won', () {
      // Rule: PAT-12.
      // Arrange
      final engine =
          _engine(history: CommandHistory(), state: FakeState(counter: 9))
            ..dispatch(const StartMatch())
            ..dispatch(PlayMove(1));

      // Act
      final result = engine.dispatch(const UndoMove());

      // Assert
      expect(result.accepted, isFalse);
      expect(engine.phase, MatchPhase.victory);
      expect(engine.state.counter, 10);
      // The history still has the move; the phase is what refuses it.
      expect(engine.canUndo, isTrue);
    });

    test('should_reject_undo_when_the_match_is_paused', () {
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(1))
        ..dispatch(const PauseMatch());

      // Act
      final undone = engine.dispatch(const UndoMove()).accepted;

      // Assert
      expect(undone, isFalse);
      expect(engine.state.counter, 1);
    });
    test('should_announce_the_undo_when_it_is_dispatched', () {
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(3));
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final undone = engine.dispatch(const UndoMove()).accepted;

      // Assert
      expect(undone, isTrue);
      expect(engine.state.counter, 0);
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'StateRestored',
      ]);
    });

    test('should_not_run_the_rules_when_a_move_is_redone', () {
      // Rule: PAT-11.
      // Arrange
      final log = <String>[];
      final engine =
          _engine(rules: (_) => FakeRules(log), history: CommandHistory())
            ..dispatch(const StartMatch())
            ..dispatch(PlayMove(3))
            ..dispatch(const UndoMove());
      log.clear();

      // Act
      final redone = engine.dispatch(const RedoMove()).accepted;

      // Assert: no turn step runs; only the outcome is evaluated again.
      expect(redone, isTrue);
      expect(log, ['evaluate']);
    });

    test('should_restore_the_state_and_the_next_draw_when_undo_is_redone', () {
      // Rule: PAT-11, APP-08.
      // Arrange: the rules draw one number from the engine's generator on
      // every move; a generator with the same seed gives the expected draws.
      late final FakeRules rules;
      final engine =
          _engine(
              rules: (random) => rules = FakeRules(null, null, random),
              history: CommandHistory(),
            )
            ..dispatch(const StartMatch())
            ..dispatch(PlayMove(3));
      final played = engine.copyState();
      final expected = SeededRandom(1)..nextInt(1000);
      engine.dispatch(const UndoMove());

      // Act
      engine.dispatch(const RedoMove());

      // Assert
      expect(engine.state.counter, played.counter);
      expect(engine.state.score, played.score);
      expect(rules.random!.nextInt(1000), expected.nextInt(1000));
    });

    test(
      'should_rewind_the_generator_when_take_turn_refuses_after_drawing',
      () {
        // Rule: PAT-11.
        // Arrange: the move is valid, so playing hands it over; taking the turn
        // draws one number, then the turn is refused because the time is up.
        final clock = FakeClock();
        late final FakeRules rules;
        final engine = _engine(
          rules: (random) => _FakeExpiringRules(
            rules = FakeRules(null, null, random),
            clock,
            const Duration(seconds: 10),
          ),
          clock: clock,
        )..dispatch(const StartMatch());
        clock.time = const Duration(seconds: 11);

        // Act
        final result = engine.dispatch(const PlayMove(1));

        // Assert: the next draw is the first of the seed, as if none was
        // made.
        expect(result.accepted, isFalse);
        expect(rules.random!.nextInt(1000), SeededRandom(1).nextInt(1000));
      },
    );

    test('should_redo_when_a_rejected_move_follows_an_undo', () {
      // Rule: APP-08.
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(3))
        ..dispatch(const UndoMove())
        ..dispatch(PlayMove(0));

      // Act
      final redone = engine.dispatch(const RedoMove()).accepted;

      // Assert
      expect(redone, isTrue);
      expect(engine.state.counter, 3);
    });
  });

  group('GameEngine score', () {
    test(
      'should_judge_the_outcome_on_the_final_score_when_a_bonus_applies',
      () {
        // Arrange: 3 points doubled to 6 by the bonus; the match is won at 6.
        final engine = _engine(
          rules: (_) => _FakeScoreTargetRules(
            BonusMultiplierScoring<FakeState>(
              const _FakeFixedScoring(3),
              factor: 2,
              when: (before, after, events) => true,
            ),
            6,
          ),
        )..dispatch(const StartMatch());

        // Act
        engine.dispatch(PlayMove(3));

        // Assert
        expect(engine.state.score, 6);
        expect(engine.phase, MatchPhase.victory);
      },
    );

    test('should_announce_the_points_after_the_bonus_when_a_move_scores', () {
      // Arrange: 3 points doubled to 6, on a score of 10.
      final engine = _engine(
        rules: (_) => FakeRules(
          null,
          BonusMultiplierScoring<FakeState>(
            const _FakeFixedScoring(3),
            factor: 2,
            when: (before, after, events) => true,
          ),
        ),
        state: FakeState(score: 10),
      )..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.dispatch(PlayMove(3));

      // Assert
      final scored = listener.events.whereType<PointsScored>().single;
      expect(scored.points, 6);
      expect(scored.score, 16);
      expect(engine.state.score, 16);
    });

    test('should_not_announce_points_when_an_accepted_move_scores_none', () {
      // Arrange
      final engine = _engine(
        rules: (_) => FakeRules(null, const _FakeFixedScoring(0)),
      )..dispatch(const StartMatch());
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final played = engine.dispatch(PlayMove(3)).accepted;

      // Assert
      expect(played, isTrue);
      expect(listener.names, contains('FakeEvent'));
      expect(listener.names, isNot(contains('PointsScored')));
      expect(engine.state.score, 0);
    });

    test('should_add_the_points_once_when_a_move_is_redone', () {
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(3))
        ..dispatch(const UndoMove());

      // Act
      engine.dispatch(const RedoMove());

      // Assert
      expect(engine.state.score, 3);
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

    test('should_rewind_the_same_generator_when_a_snapshot_is_restored', () {
      // Rule: PAT-04.
      // Arrange
      late final FakeRules rules;
      final engine = _engine(
        rules: (random) => rules = FakeRules(null, null, random),
      );
      final memento = engine.capture();
      final first = rules.random!.nextInt(1000);

      // Act
      engine.restore(memento);

      // Assert
      expect(rules.random!.nextInt(1000), first);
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

  group('GameEngine clock', () {
    test('should_not_count_paused_time_when_match_is_paused', () {
      // Arrange
      final clock = FakeClock();
      final engine = _engine(clock: clock)..dispatch(const StartMatch());

      // Act
      clock.time = const Duration(seconds: 5);
      engine.dispatch(const PauseMatch());
      clock.time = const Duration(seconds: 50);
      engine.dispatch(const ResumeMatch());
      clock.time = const Duration(seconds: 52);

      // Assert
      expect(engine.elapsed, const Duration(seconds: 7));
    });

    test('should_stop_the_time_when_the_match_is_won', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final engine = _engine(clock: clock)..dispatch(const StartMatch());
      clock.time = const Duration(seconds: 5);

      // Act
      engine.dispatch(PlayMove(10));
      clock.time = const Duration(seconds: 40);

      // Assert
      expect(engine.elapsed, const Duration(seconds: 5));
    });

    test('should_stop_the_time_when_the_match_is_lost', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final engine = _engine(clock: clock)..dispatch(const StartMatch());
      clock.time = const Duration(seconds: 5);

      // Act
      engine.dispatch(PlayMove(-5));
      clock.time = const Duration(seconds: 40);

      // Assert
      expect(engine.elapsed, const Duration(seconds: 5));
    });
  });

  group('GameEngine move counter', () {
    test('should_count_one_move_when_a_move_is_accepted', () {
      // Rule: FIT-10.
      // Arrange
      final engine = _engine()..dispatch(const StartMatch());

      // Act
      engine.dispatch(PlayMove(3));

      // Assert
      expect(engine.moves, 1);
    });

    test('should_not_count_a_move_when_it_is_rejected', () {
      // Rule: FIT-10.
      // Arrange
      final engine = _engine()..dispatch(const StartMatch());

      // Act
      engine.dispatch(PlayMove(0));

      // Assert
      expect(engine.moves, 0);
    });

    test('should_keep_the_count_when_moves_are_undone_and_redone', () {
      // Rule: FIT-10.
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(3))
        ..dispatch(PlayMove(2));

      // Act
      engine
        ..dispatch(const UndoMove())
        ..dispatch(const UndoMove());
      final afterUndo = engine.moves;
      engine
        ..dispatch(const RedoMove())
        ..dispatch(const RedoMove());

      // Assert
      expect(afterUndo, 2);
      expect(engine.moves, 2);
    });

    test('should_add_one_when_a_move_is_played_after_an_undo', () {
      // Rule: FIT-10.
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..dispatch(const StartMatch())
        ..dispatch(PlayMove(3))
        ..dispatch(const UndoMove());

      // Act
      engine.dispatch(PlayMove(2));

      // Assert
      expect(engine.moves, 2);
    });
  });

  group('GameEngine time and undo', () {
    test('should_keep_the_time_running_when_a_move_is_undone_and_redone', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final engine = _engine(clock: clock, history: CommandHistory())
        ..dispatch(const StartMatch());
      clock.time = const Duration(seconds: 5);
      engine.dispatch(PlayMove(3));
      clock.time = const Duration(seconds: 8);

      // Act
      engine
        ..dispatch(const UndoMove())
        ..dispatch(const RedoMove());
      clock.time = const Duration(seconds: 10);

      // Assert
      expect(engine.elapsed, const Duration(seconds: 10));
    });
  });

  group('GameEngine delivery', () {
    test('should_deliver_every_event_and_then_throw_when_the_sink_throws', () {
      // Rule: PAT-10.
      // Arrange: a listener that fails, and a sink that fails to take it.
      final engine = _engine(
        state: FakeState(counter: 8),
        listenerErrors: const _FakeThrowingErrorSink(),
      )..dispatch(const StartMatch());
      final failing = FakeRecordingListener()
        ..onEachEvent = (_) => throw StateError('listener failed');
      final recorder = FakeRecordingListener();
      engine
        ..subscribe(failing)
        ..subscribe(recorder);

      // Act
      void play() => engine.dispatch(PlayMove(2));

      // Assert: the sink's error surfaces only after the whole action was
      // announced to everyone, and the move stays played.
      expect(
        play,
        throwsA(
          isA<StateError>().having((e) => e.message, 'message', 'sink failed'),
        ),
      );
      expect(recorder.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchWon',
      ]);
      expect(engine.state.counter, 10);
      expect(engine.phase, MatchPhase.victory);
    });

    test('should_accept_new_actions_when_the_sink_threw_before', () {
      // Rule: PAT-10.
      // Arrange
      final engine = _engine(listenerErrors: const _FakeThrowingErrorSink())
        ..dispatch(const StartMatch());
      final failing = FakeRecordingListener()
        ..onEachEvent = (_) => throw StateError('listener failed');
      engine.subscribe(failing);
      try {
        engine.dispatch(PlayMove(2));
      } on StateError {
        // The sink's error ends this first play.
      }
      engine.unsubscribe(failing);

      // Act
      final played = engine.dispatch(PlayMove(1)).accepted;

      // Assert: the first move stayed, and the old error is not thrown again.
      expect(played, isTrue);
      expect(engine.state.counter, 3);
      expect(engine.phase, MatchPhase.playing);
    });

    test('should_deliver_and_report_every_event_when_a_listener_throws', () {
      // Rule: PAT-10.
      // Arrange
      final errors = FakeListenerErrorSink();
      final engine = _engine(
        state: FakeState(counter: 8),
        listenerErrors: errors,
      )..dispatch(const StartMatch());
      final failing = FakeRecordingListener()
        ..onEachEvent = (_) => throw StateError('listener failed');
      final recorder = FakeRecordingListener();
      engine
        ..subscribe(failing)
        ..subscribe(recorder);

      // Act
      final played = engine.dispatch(PlayMove(2)).accepted;

      // Assert: everyone heard everything, and each error was reported with
      // the event it was thrown on.
      expect(played, isTrue);
      expect(errors.errors, everyElement(isStateError));
      expect([for (final event in errors.events) event.name], failing.names);
      expect(failing.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchWon',
      ]);
      expect(recorder.names, failing.names);
      expect(engine.phase, MatchPhase.victory);
    });
  });
}
