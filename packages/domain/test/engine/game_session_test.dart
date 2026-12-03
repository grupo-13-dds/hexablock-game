import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/engine/decorators/bonus_multiplier_scoring.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_match_end_listener.dart';
import 'package:domain/engine/i_match_timer.dart';
import 'package:domain/engine/i_move_counter.dart';
import 'package:domain/engine/i_outcome.dart';
import 'package:domain/engine/lost.dart';
import 'package:domain/engine/still_playing.dart';
import 'package:domain/engine/won.dart';
import 'package:domain/engine/turn_result.dart';
import 'package:domain/engine/turn_template.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/shared/i_scoring_policy.dart';
import 'package:domain/engine/events/listener_failed.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/i_match_event_visitor.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/engine/events/match_paused.dart';
import 'package:domain/engine/events/match_resumed.dart';
import 'package:domain/engine/events/match_started.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

/// Builds a session of one kind for the fake game, in the menu, the way
/// [fakeSession] and [fakeUndoableSession] do.
typedef _BuildSession =
    IGameSession<FakeCell, int, FakeState, IDomainEvent> Function({
      IGameRules<FakeCell, int, FakeState, IDomainEvent>? rules,
      FakeState? state,
      FakeClock? clock,
      FakeListenerFailures? failures,
      IMoveCounter? moveCounter,
      IMatchTimer? timer,
    });

void main() {
  // The match code is written in both sessions (no shared class), so every
  // match scenario runs against both, which keeps the two copies in step.
  _matchScenarios('GameSession', fakeSession);
  _matchScenarios('UndoableGameSession', fakeUndoableSession);

  group('GameSession', () {
    test('should_offer_no_undo_when_the_session_is_created', () {
      // Rule: SOL-01, LIN-10.
      // Arrange / Act
      final session = fakeSession();

      // Assert: no undo or redo request exists to make.
      expect(session, isNot(isA<IUndoable>()));
    });
  });
}

/// The scenarios every session must pass, for the [kind] [build] makes.
void _matchScenarios(String kind, _BuildSession build) {
  group('$kind with an injected counter and timer', () {
    test('should_drive_the_injected_counter_and_timer_when_a_match_runs', () {
      // Rule: FIT-10, FIT-11.
      // Arrange: the session holds them through IMoveCounter and IMatchTimer.
      final counter = _FakeMoveCounter();
      final timer = _FakeMatchTimer();
      final session = build(moveCounter: counter, timer: timer);

      // Act
      session
        ..start()
        ..play(4)
        ..pause();

      // Assert: one accepted move; the clock resumed on playing and
      // resolving, and paused on pausing.
      expect(counter.moves, 1);
      expect(session.moves, 1);
      expect(timer.calls, ['resume', 'resume', 'resume', 'pause']);
    });
  });
  group('$kind states', () {
    test('should_play_a_whole_match_when_the_cell_type_is_a_fake', () {
      // Rule: TST-02.
      // Arrange: the fake cell and fake game; no variant is built or
      // imported, so the session depends on none.
      final session = build()..start();

      // Act
      final results = [session.play(4), session.play(6)];

      // Assert
      expect([for (final r in results) r.accepted], [true, true]);
      expect(session.phase, MatchPhase.victory);
      expect(session.moves, 2);
      expect(session.copyState().score, 10);
      expect(session.copyState().board.at(HexCoord.origin), isA<FakeCell>());
    });

    test('should_be_in_menu_state_when_created', () {
      // Arrange / Act
      final session = build();

      // Assert
      expect(session.phase, MatchPhase.menu);
    });

    test('should_move_to_playing_and_announce_when_started', () {
      // Arrange
      final session = build();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      session.start();

      // Assert
      expect(session.phase, MatchPhase.playing);
      expect(listener.names, ['MatchStarted']);
    });

    test('should_reject_the_move_when_match_has_not_started', () {
      // Arrange
      final session = build();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      final played = session.play(1).accepted;

      // Assert
      expect(played, isFalse);
      expect(session.copyState().counter, 0);
      expect(listener.events.single, isA<MoveRejected>());
    });

    test('should_reject_a_second_start_when_already_playing', () {
      // Arrange
      final session = build()..start();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      session.start();

      // Assert
      expect(listener.names, ['MoveRejected']);
      expect(session.phase, MatchPhase.playing);
    });

    test('should_move_to_victory_and_announce_when_outcome_is_won', () {
      // Arrange
      final session = build(state: FakeState(counter: 8))..start();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      final played = session.play(2).accepted;

      // Assert
      expect(played, isTrue);
      expect(session.phase, MatchPhase.victory);
      expect(listener.names, ['FakeEvent', 'MatchWon']);
    });

    test('should_move_to_game_over_and_announce_when_outcome_is_lost', () {
      // Arrange
      final session = build(state: FakeState(counter: -4))..start();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      session.play(-1);

      // Assert
      expect(session.phase, MatchPhase.gameOver);
      expect(listener.names, ['FakeEvent', 'MatchLost']);
    });

    test('should_report_the_announced_won_result_when_the_move_wins', () {
      // Rule: PAT-12, APP-09.
      // Arrange: one move of 2 takes the counter from 8 to 10, a win.
      final session = build(state: FakeState(counter: 8))..start();
      final announced = FakeRecordingListener();
      session
        ..subscribeTurns(announced)
        ..subscribeMatch(announced.match);
      final endings = _FakeMatchEndListener();

      // Act
      session.play(2).reportEndingTo(endings);

      // Assert: the result the move reports is the one MatchWon announced.
      final won = announced.events.whereType<MatchWon>().single.result;
      expect(
        [endings.results, won.won],
        [
          [same(won)],
          true,
        ],
      );
    });

    test('should_report_the_announced_lost_result_when_the_move_loses', () {
      // Rule: PAT-12, APP-09.
      // Arrange: one move of -1 takes the counter from -4 to -5, a loss.
      final session = build(state: FakeState(counter: -4))..start();
      final announced = FakeRecordingListener();
      session
        ..subscribeTurns(announced)
        ..subscribeMatch(announced.match);
      final endings = _FakeMatchEndListener();

      // Act
      session.play(-1).reportEndingTo(endings);

      // Assert: the result the move reports is the one MatchLost announced.
      final lost = announced.events.whereType<MatchLost>().single.result;
      expect(
        [endings.results, lost.won],
        [
          [same(lost)],
          false,
        ],
      );
    });

    test('should_tell_conclude_the_match_was_won_when_the_outcome_is_won', () {
      // Rule: PAT-12.
      // Arrange: one move of 2 takes the counter from 8 to 10, a win.
      final rules = _FakeConcludeRecordingRules(FakeRules());
      final session = build(state: FakeState(counter: 8), rules: rules)
        ..start();

      // Act
      session.play(2);

      // Assert: the outcome told the rules; they did not judge it again.
      expect(session.phase, MatchPhase.victory);
      expect(rules.concluded, [true]);
    });

    test(
      'should_tell_conclude_the_match_was_lost_when_the_outcome_is_lost',
      () {
        // Rule: PAT-12.
        // Arrange: one move of -1 takes the counter from -4 to -5, a loss.
        final rules = _FakeConcludeRecordingRules(FakeRules());
        final session = build(state: FakeState(counter: -4), rules: rules)
          ..start();

        // Act
        session.play(-1);

        // Assert
        expect(session.phase, MatchPhase.gameOver);
        expect(rules.concluded, [false]);
      },
    );

    test('should_pause_and_resume_with_announcements_when_requested', () {
      // Arrange
      final session = build()..start();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      session.pause();
      final pausedName = session.phase;
      session.resume();

      // Assert
      expect(pausedName, MatchPhase.paused);
      expect(session.phase, MatchPhase.playing);
      expect(listener.names, ['MatchPaused', 'MatchResumed']);
    });

    test('should_reject_resume_when_the_match_is_not_paused', () {
      // Arrange
      final session = build()..start();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      session.resume();

      // Assert
      expect(listener.names, ['MoveRejected']);
    });

    test(
      'should_reject_a_nested_play_without_a_second_rejection_when_listener_replays',
      () {
        // Arrange
        final session = build()..start();
        final listener = FakeRecordingListener();
        final seenStates = <MatchPhase>[];
        bool? nestedResult;
        var replayed = false;
        listener.onEachEvent = (event) {
          if (event.name == 'FakeEvent' && !replayed) {
            replayed = true;
            seenStates.add(session.phase);
            nestedResult = session.play(5).accepted;
          }
        };
        session
          ..subscribeTurns(listener)
          ..subscribeMatch(listener.match);

        // Act
        final played = session.play(1).accepted;

        // Assert
        expect(seenStates, [MatchPhase.resolving]);
        expect(nestedResult, isFalse);
        expect(played, isTrue);
        expect(session.copyState().counter, 1);
        expect(session.phase, MatchPhase.playing);
        expect(listener.names, ['FakeEvent']);
      },
    );
  });
  group('$kind re-entrancy and failures', () {
    test('should_return_the_rejection_when_resolving_refuses_the_move', () {
      // Rule: PAT-12.
      // Arrange: the rules validate the move, then refuse the turn once the
      // time is up, so the refusal happens inside resolving.
      final clock = FakeClock();
      final session = build(
        rules: _FakeExpiringRules(
          FakeRules(),
          clock,
          const Duration(seconds: 10),
        ),
        clock: clock,
      )..start();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);
      clock.time = const Duration(seconds: 11);

      // Act
      final result = session.play(1);

      // Assert: the result of the last transition, not of the hand-over.
      expect(result.accepted, isFalse);
      expect(result.reason, 'expired');
      expect(listener.names, ['MoveRejected']);
      expect(session.phase, MatchPhase.playing);
    });

    test(
      'should_keep_the_move_and_announce_each_failure_when_a_listener_throws',
      () {
        // Rule: PAT-10.
        // Arrange
        final failures = FakeListenerFailures();
        final session = build(state: FakeState(counter: 9), failures: failures)
          ..start();
        final listener = FakeRecordingListener()
          ..onEachEvent = (event) => throw StateError('listener failed');
        session
          ..subscribeTurns(listener)
          ..subscribeMatch(listener.match);

        // Act
        final played = session.play(1).accepted;

        // Assert: each error is announced with its event, never thrown at the
        // caller.
        expect(played, isTrue);
        expect([
          for (final f in failures.failures) f.error,
        ], everyElement(isStateError));
        expect(
          [for (final f in failures.failures) f.event.name],
          ['FakeEvent', 'MatchWon'],
        );
        expect(session.copyState().counter, 10);
        expect(session.phase, MatchPhase.victory);
      },
    );

    test('should_accept_new_actions_when_a_listener_threw_before', () {
      // Rule: PAT-10.
      // Arrange
      final session = build(failures: FakeListenerFailures())..start();
      final listener = FakeRecordingListener()
        ..onEachEvent = (event) => throw StateError('listener failed');
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match)
        ..play(2)
        ..unsubscribeTurns(listener)
        ..unsubscribeMatch(listener.match);

      // Act
      final played = session.play(1).accepted;

      // Assert
      expect(played, isTrue);
      expect(session.copyState().counter, 3);
    });

    test('should_not_recurse_when_a_listener_plays_on_every_rejection', () {
      // Arrange
      final session = build()..start();
      final listener = FakeRecordingListener();
      final nested = <bool>[];
      listener.onEachEvent = (event) {
        if (event.name == 'MoveRejected') {
          nested.add(session.play(0).accepted);
        }
      };
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      final played = session.play(0).accepted;

      // Assert
      expect(played, isFalse);
      expect(nested, [false]);
      // Playing refuses the move itself: the match never enters resolving.
      expect(listener.names, ['MoveRejected']);
      expect(session.phase, MatchPhase.playing);
    });

    test(
      'should_leave_the_next_draw_unchanged_when_take_turn_refuses_after_drawing',
      () {
        // Rule: PAT-11.
        // Arrange: the move is valid, so playing hands it over; taking the turn
        // draws one number, then the turn is refused because the time is up.
        final clock = FakeClock();
        final session = build(
          rules: _FakeExpiringRules(
            FakeRules(),
            clock,
            const Duration(seconds: 10),
          ),
          state: FakeState(random: SeededRandom(1)),
          clock: clock,
        )..start();
        clock.time = const Duration(seconds: 11);

        // Act
        final result = session.play(1);

        // Assert: the next draw is the first of the seed, as if none was
        // made.
        expect(result.accepted, isFalse);
        expect(
          session.copyState().random.nextInt(1000),
          SeededRandom(1).nextInt(1000),
        );
      },
    );
  });
  group('$kind moves', () {
    test('should_apply_the_move_and_publish_rule_events_when_accepted', () {
      // Arrange
      final session = build()..start();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      final played = session.play(3).accepted;

      // Assert
      expect(played, isTrue);
      expect(session.copyState().counter, 3);
      expect(session.copyState().score, 3);
      expect(listener.names, ['FakeEvent']);
    });

    test('should_keep_state_and_publish_rejection_when_move_is_invalid', () {
      // Arrange
      final session = build(state: FakeState(counter: 2))..start();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      final played = session.play(0).accepted;

      // Assert
      expect(played, isFalse);
      expect(session.copyState().counter, 2);
      // Playing refuses the move itself: the match never enters resolving.
      expect(listener.names, ['MoveRejected']);
      expect(session.phase, MatchPhase.playing);
      expect(
        listener.events.whereType<MoveRejected>().single.reason,
        'zero is not a move',
      );
      expect(session.phase, MatchPhase.playing);
    });

    test('should_return_a_copy_when_the_state_is_copied', () {
      // Rule: PAT-04.
      // Arrange
      final session = build()..start();

      // Act
      session.copyState().counter = 99;

      // Assert
      expect(session.copyState().counter, 0);
    });
  });
  group('$kind listeners', () {
    test('should_deliver_events_in_order_to_every_listener_when_playing', () {
      // Arrange
      final session = build();
      final a = FakeRecordingListener();
      final b = FakeRecordingListener();
      session
        ..subscribeTurns(a)
        ..subscribeMatch(a.match)
        ..subscribeTurns(b)
        ..subscribeMatch(b.match);

      // Act
      session
        ..start()
        ..play(1)
        ..pause();

      // Assert
      expect(a.names, ['MatchStarted', 'FakeEvent', 'MatchPaused']);
      expect(b.names, a.names);
    });

    test('should_stop_delivering_events_when_listener_unsubscribes', () {
      // Arrange
      final session = build();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);
      session.start();

      // Act
      session
        ..unsubscribeTurns(listener)
        ..unsubscribeMatch(listener.match);
      session.play(1);

      // Assert
      expect(listener.names, ['MatchStarted']);
    });

    test('should_deliver_once_when_listener_subscribes_twice', () {
      // Arrange
      final session = build();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match)
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      session.start();

      // Assert
      expect(listener.names, ['MatchStarted']);
    });

    test('should_hear_only_its_channel_when_an_observer_subscribes_to_one', () {
      // Rule: PAT-10.
      // Arrange
      final session = build();
      final turns = FakeRecordingListener();
      final match = FakeRecordingListener();
      session
        ..subscribeTurns(turns)
        ..subscribeMatch(match.match)
        ..start();

      // Act
      session.play(1);

      // Assert
      expect(turns.names, ['FakeEvent']);
      expect(match.names, ['MatchStarted']);
    });

    test(
      'should_see_the_move_counted_on_the_board_when_its_events_are_heard',
      () {
        // Rule: PAT-10.
        // Arrange
        final session = build()..start();
        final counters = <int>[];
        final moves = <int>[];
        final listener = FakeRecordingListener()
          ..onEachEvent = (_) {
            counters.add(session.copyState().counter);
            moves.add(session.moves);
          };
        session.subscribeTurns(listener);

        // Act
        session.play(3);

        // Assert: the observer already sees the move on the board, counted.
        expect(counters, [3]);
        expect(moves, [1]);
      },
    );

    test(
      'should_hand_each_match_event_to_its_own_visit_method_when_observed',
      () {
        // Rule: PAT-10.
        // Arrange
        final session = build(state: FakeState(counter: 8));
        final visitor = FakeMatchEventVisitor();
        session.subscribeMatch(visitor);

        // Act
        session
          ..start()
          ..pause()
          ..resume()
          ..start()
          ..play(2);

        // Assert
        expect(visitor.visited, [
          'started',
          'paused',
          'resumed',
          'rejected',
          'won',
        ]);
      },
    );
  });
  group('$kind score', () {
    test(
      'should_judge_the_outcome_on_the_final_score_when_a_bonus_applies',
      () {
        // Arrange: 3 points doubled to 6 by the bonus; the match is won at 6.
        final session = build(
          rules: _FakeScoreTargetRules(
            BonusMultiplierScoring<FakeState>(
              const _FakeFixedScoring(3),
              factor: 2,
              when: (before, after) => true,
            ),
            6,
          ),
        )..start();

        // Act
        session.play(3);

        // Assert
        expect(session.copyState().score, 6);
        expect(session.phase, MatchPhase.victory);
      },
    );

    test('should_add_the_points_after_the_bonus_when_a_move_scores', () {
      // Arrange: 3 points doubled to 6, on a score of 10.
      final session = build(
        rules: FakeRules(
          null,
          BonusMultiplierScoring<FakeState>(
            const _FakeFixedScoring(3),
            factor: 2,
            when: (before, after) => true,
          ),
        ),
        state: FakeState(score: 10),
      )..start();

      // Act
      session.play(3);

      // Assert
      expect(session.copyState().score, 16);
    });

    test('should_announce_the_move_when_an_accepted_move_scores_none', () {
      // Arrange
      final session = build(rules: FakeRules(null, const _FakeFixedScoring(0)))
        ..start();
      final listener = FakeRecordingListener();
      session
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match);

      // Act
      final played = session.play(3).accepted;

      // Assert
      expect(played, isTrue);
      expect(listener.names, ['FakeEvent']);
      expect(session.copyState().score, 0);
    });
  });
  group('$kind clock', () {
    test('should_not_count_paused_time_when_match_is_paused', () {
      // Arrange
      final clock = FakeClock();
      final session = build(clock: clock)..start();

      // Act
      clock.time = const Duration(seconds: 5);
      session.pause();
      clock.time = const Duration(seconds: 50);
      session.resume();
      clock.time = const Duration(seconds: 52);

      // Assert
      expect(session.elapsed, const Duration(seconds: 7));
    });

    test('should_stop_the_time_when_the_match_is_won', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final session = build(clock: clock)..start();
      clock.time = const Duration(seconds: 5);

      // Act
      session.play(10);
      clock.time = const Duration(seconds: 40);

      // Assert
      expect(session.elapsed, const Duration(seconds: 5));
    });

    test('should_stop_the_time_when_the_match_is_lost', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final session = build(clock: clock)..start();
      clock.time = const Duration(seconds: 5);

      // Act
      session.play(-5);
      clock.time = const Duration(seconds: 40);

      // Assert
      expect(session.elapsed, const Duration(seconds: 5));
    });
  });
  group('$kind move counter', () {
    test('should_count_one_move_when_a_move_is_accepted', () {
      // Rule: FIT-10.
      // Arrange
      final session = build()..start();

      // Act
      session.play(3);

      // Assert
      expect(session.moves, 1);
    });

    test('should_not_count_a_move_when_it_is_rejected', () {
      // Rule: FIT-10.
      // Arrange
      final session = build()..start();

      // Act
      session.play(0);

      // Assert
      expect(session.moves, 0);
    });
  });
  group('$kind delivery', () {
    test(
      'should_announce_the_failures_after_the_request_events_when_a_listener_throws',
      () {
        // Rule: PAT-10.
        // Arrange
        final failures = FakeListenerFailures();
        final session = build(state: FakeState(counter: 8), failures: failures)
          ..start();
        final failing = FakeRecordingListener()
          ..onEachEvent = (_) => throw StateError('listener failed');
        final converter = FakeRecordingListener();
        session
          ..subscribeTurns(failing)
          ..subscribeMatch(failing.match)
          ..subscribeTurns(converter)
          ..subscribeMatch(converter.match);

        // Act
        final played = session.play(2).accepted;

        // Assert: everyone heard the whole move, and the failure channel one
        // failure for each event the failing listener threw on.
        expect(played, isTrue);
        expect(converter.names, ['FakeEvent', 'MatchWon']);
        expect(
          [for (final f in failures.failures) f.event.name],
          ['FakeEvent', 'MatchWon'],
        );
        expect(session.phase, MatchPhase.victory);
      },
    );

    test(
      'should_drop_the_error_when_a_listener_throws_while_hearing_a_failure',
      () {
        // Rule: PAT-10.
        // Arrange: observers that throw on everything, failures included.
        final failures = FakeListenerFailures();
        final session = build(state: FakeState(counter: 8), failures: failures)
          ..start();
        final failing = FakeRecordingListener()
          ..onEachEvent = (_) => throw StateError('listener failed');
        final failingOnFailures = FakeRecordingListener<ListenerFailed>()
          ..onEachEvent = (_) => throw StateError('listener failed');
        session
          ..subscribeTurns(failing)
          ..subscribeMatch(failing.match)
          ..subscribeFailures(failingOnFailures);

        // Act
        final played = session.play(2).accepted;

        // Assert: its errors on the two failures are dropped, not announced
        // again, so no chain starts.
        expect(played, isTrue);
        expect(failingOnFailures.events, hasLength(2));
        expect(failures.failures, hasLength(2));
        expect([
          for (final f in failures.failures) f.event.name,
        ], isNot(contains('ListenerFailed')));
      },
    );

    test('should_announce_no_old_failure_when_the_next_request_runs', () {
      // Rule: PAT-10.
      // Arrange
      final failures = FakeListenerFailures();
      final session = build(failures: failures)..start();
      final failing = FakeRecordingListener()
        ..onEachEvent = (_) => throw StateError('listener failed');
      session
        ..subscribeTurns(failing)
        ..subscribeMatch(failing.match)
        ..play(2)
        ..unsubscribeTurns(failing)
        ..unsubscribeMatch(failing.match);
      final before = failures.failures.length;

      // Act
      final played = session.play(1).accepted;

      // Assert: the first move stayed, and no failure is announced again.
      expect(played, isTrue);
      expect(failures.failures, hasLength(before));
      expect(session.copyState().counter, 3);
      expect(session.phase, MatchPhase.playing);
    });
  });
  group('$kind transitions', () {
    test('should_announce_the_turn_and_the_win_in_resolving_when_won', () {
      // Rule: PAT-10, PAT-12.
      // Arrange
      final listener = FakeRecordingListener();
      final session = build()
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match)
        ..start();
      listener.events.clear();
      session.play(8);
      listener.events.clear();
      final heard = <MatchPhase>[];
      listener.onEachEvent = (_) => heard.add(session.phase);

      // Act
      session.play(2);

      // Assert
      expect(listener.names, ['FakeEvent', 'MatchWon']);
      expect(heard, [MatchPhase.resolving, MatchPhase.resolving]);
      expect(session.phase, MatchPhase.victory);
    });

    test('should_start_the_clock_when_the_match_goes_from_menu_to_playing', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final clock = FakeClock();
      final session = build(clock: clock);

      // Act
      session.start();
      clock.time = const Duration(seconds: 7);

      // Assert
      expect(session.elapsed, const Duration(seconds: 7));
    });

    test('should_never_pause_the_clock_when_a_move_goes_through_resolving', () {
      // Rule: FIT-11, PAT-12.
      // Arrange: five seconds pass while the move is in resolving; a clock
      // stopped there would not count them.
      final clock = FakeClock();
      final listener = FakeRecordingListener()
        ..onEachEvent = (_) => clock.time += const Duration(seconds: 5);
      final session = build(clock: clock)..start();
      session.subscribeTurns(listener);

      // Act: Playing -> Resolving -> Playing; the move's event is heard in
      // resolving.
      session.play(1);

      // Assert
      expect(session.phase, MatchPhase.playing);
      expect(session.elapsed, const Duration(seconds: 5));
    });

    test('should_count_on_from_the_paused_total_when_the_match_resumes', () {
      // Rule: FIT-11, PAT-12.
      // Arrange: 3 s playing, then paused until 10 s.
      final clock = FakeClock();
      final session = build(clock: clock)..start();
      clock.time = const Duration(seconds: 3);
      session.pause();
      clock.time = const Duration(seconds: 10);

      // Act: resume, then 4 s more of playing.
      session.resume();
      clock.time = const Duration(seconds: 14);

      // Assert: only the playing time, 3 + 4.
      expect(session.elapsed, const Duration(seconds: 7));
    });

    test(
      'should_keep_the_clock_growing_when_a_move_goes_through_resolving',
      () {
        // Rule: FIT-11, PAT-12.
        // Arrange
        final clock = FakeClock();
        final session = build(clock: clock)..start();
        clock.time = const Duration(seconds: 5);

        // Act: Playing -> Resolving -> Playing, then 3 s more.
        session.play(1);
        final afterMove = session.elapsed;
        clock.time = const Duration(seconds: 8);

        // Assert: no reset and no pause across the move.
        expect(afterMove, const Duration(seconds: 5));
        expect(session.elapsed, const Duration(seconds: 8));
      },
    );

    test('should_stop_the_clock_when_the_match_is_paused', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final clock = FakeClock();
      final session = build(clock: clock)..start();
      clock.time = const Duration(seconds: 2);

      // Act
      session.pause();
      clock.time = const Duration(seconds: 50);

      // Assert
      expect(session.elapsed, const Duration(seconds: 2));
    });

    test('should_stop_the_clock_when_the_match_is_won', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final clock = FakeClock();
      final session = build(clock: clock)..start();
      clock.time = const Duration(seconds: 3);

      // Act
      session.play(10);
      clock.time = const Duration(seconds: 40);

      // Assert
      expect(session.phase, MatchPhase.victory);
      expect(session.elapsed, const Duration(seconds: 3));
    });

    test('should_stop_the_clock_when_the_match_is_lost', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final clock = FakeClock();
      final session = build(clock: clock)..start();
      clock.time = const Duration(seconds: 4);

      // Act
      session.play(-5);
      clock.time = const Duration(seconds: 40);

      // Assert
      expect(session.phase, MatchPhase.gameOver);
      expect(session.elapsed, const Duration(seconds: 4));
    });

    test('should_refuse_without_events_when_asked_while_announcing', () {
      // Rule: PAT-10.
      // Arrange
      final listener = FakeRecordingListener();
      final session = build()
        ..subscribeTurns(listener)
        ..subscribeMatch(listener.match)
        ..start();
      listener.events.clear();
      final nested = <bool>[];
      listener.onEachEvent = (_) => nested.add(session.play(1).accepted);

      // Act
      session.play(1);

      // Assert
      expect(nested, everyElement(isFalse));
      expect(listener.names, ['FakeEvent']);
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

/// Test-only rules that add each move to the counter and win once the score
/// reaches [_target], scoring with the policy they are given.
final class _FakeScoreTargetRules
    extends TurnTemplate<FakeCell, int, FakeState, IDomainEvent> {
  _FakeScoreTargetRules(super.scoring, this._target);

  final int _target;

  @override
  ActionResult validate(FakeState state, int move) =>
      const ActionResult.accepted();

  @override
  void apply(FakeState state, int move, List<IDomainEvent> events) {
    state.counter += move;
  }

  @override
  IOutcome evaluate(FakeState state) =>
      state.score >= _target ? const Won() : const StillPlaying();
}

/// Test-only rules that play as [_inner] and record the `won` flag each
/// conclusion receives, so a test can see who decided it.
final class _FakeConcludeRecordingRules
    implements IGameRules<FakeCell, int, FakeState, IDomainEvent> {
  _FakeConcludeRecordingRules(this._inner);

  final IGameRules<FakeCell, int, FakeState, IDomainEvent> _inner;

  /// The `won` flag of every conclusion, in order.
  final List<bool> concluded = [];

  @override
  ActionResult validate(FakeState state, int move) =>
      _inner.validate(state, move);

  @override
  TurnResult<FakeState, IDomainEvent> takeTurn(FakeState state, int move) =>
      _inner.takeTurn(state, move);

  @override
  IOutcome evaluate(FakeState state) => _inner.evaluate(state);

  @override
  GameResult conclude(FakeState state, Duration elapsed, {required bool won}) {
    concluded.add(won);
    return _inner.conclude(state, elapsed, won: won);
  }
}

/// Keeps every result it is told a match ended with.
final class _FakeMatchEndListener implements IMatchEndListener {
  final List<GameResult> results = [];

  @override
  void onMatchEnded(GameResult result) => results.add(result);
}

/// Earns a fixed number of points on every turn.
final class _FakeFixedScoring implements IScoringPolicy<FakeState> {
  const _FakeFixedScoring(this._points);

  final int _points;

  @override
  int pointsFor(FakeState before, FakeState after) => _points;
}

/// A move counter that records each increment, injected in place of
/// `MoveCounter`.
final class _FakeMoveCounter implements IMoveCounter {
  @override
  int moves = 0;

  @override
  void increment() => moves++;
}

/// A match timer that records each call, injected in place of `MatchTimer`.
final class _FakeMatchTimer implements IMatchTimer {
  final List<String> calls = [];

  @override
  Duration get elapsed => Duration.zero;

  @override
  void pause() => calls.add('pause');

  @override
  void resume() => calls.add('resume');
}

/// Records which visit method each match event called, in order.
final class FakeMatchEventVisitor
    implements IObserver<IMatchEvent>, IMatchEventVisitor {
  final visited = <String>[];

  @override
  void onEvent(IMatchEvent event) => event.accept(this);

  @override
  void visitStarted(MatchStarted event) => visited.add('started');

  @override
  void visitPaused(MatchPaused event) => visited.add('paused');

  @override
  void visitResumed(MatchResumed event) => visited.add('resumed');

  @override
  void visitRejected(MoveRejected event) => visited.add('rejected');

  @override
  void visitRestored(StateRestored event) => visited.add('restored');

  @override
  void visitWon(MatchWon event) => visited.add('won');

  @override
  void visitLost(MatchLost event) => visited.add('lost');
}
