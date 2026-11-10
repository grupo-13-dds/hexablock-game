import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/decorators/bonus_multiplier_scoring.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/engine/turn_result.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/points_scored.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/turn_template.dart';
import 'package:domain/engine/validation.dart';
import 'package:domain/shared/i_scoring_policy.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

GameEngine<FakeCell, int, FakeState> _engine({
  CommandHistory? history,
  MatchTimer? timer,
  FakeState? state,
  MoveCounter? moveCounter,
}) => GameEngine<FakeCell, int, FakeState>(
  FakeRules(),
  state ?? FakeState(),
  initial: const MenuState<FakeCell, int, FakeState>(),
  random: SeededRandom(1),
  moveCounter: moveCounter ?? MoveCounter(),
  timer: timer ?? MatchTimer(FakeClock()),
  history: history,
);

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
  TurnResult<FakeState> takeTurn(FakeState state, int move) => _expired
      ? TurnResult<FakeState>(
          state: state,
          rejection: 'expired',
          outcome: Outcome.lost,
        )
      : _inner.takeTurn(state, move);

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
    test('should_be_in_menu_state_when_created', () {
      // Arrange / Act
      final engine = _engine();

      // Assert
      expect(engine.matchState.name, 'menu');
    });

    test('should_move_to_playing_and_announce_when_started', () {
      // Arrange
      final engine = _engine();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.start();

      // Assert
      expect(engine.matchState.name, 'playing');
      expect(listener.names, ['MatchStateChanged', 'MatchStarted']);
    });

    test('should_reject_the_move_when_match_has_not_started', () {
      // Arrange
      final engine = _engine();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final played = engine.play(1);

      // Assert
      expect(played, isFalse);
      expect(engine.state.counter, 0);
      expect(listener.events.single, isA<MoveRejected>());
    });

    test('should_reject_a_second_start_when_already_playing', () {
      // Arrange
      final engine = _engine()..start();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.start();

      // Assert
      expect(listener.names, ['MoveRejected']);
      expect(engine.matchState.name, 'playing');
    });

    test('should_move_to_victory_and_announce_when_outcome_is_won', () {
      // Arrange
      final engine = _engine(state: FakeState(counter: 8))..start();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final played = engine.play(2);

      // Assert
      expect(played, isTrue);
      expect(engine.matchState.name, 'victory');
      expect(listener.names, [
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchStateChanged',
        'MatchWon',
      ]);
    });

    test('should_move_to_game_over_and_announce_when_outcome_is_lost', () {
      // Arrange
      final engine = _engine(state: FakeState(counter: -4))..start();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.play(-1);

      // Assert
      expect(engine.matchState.name, 'game over');
      expect(listener.names, [
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchStateChanged',
        'MatchLost',
      ]);
    });

    test('should_pause_and_resume_with_announcements_when_requested', () {
      // Arrange
      final engine = _engine()..start();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.pause();
      final pausedName = engine.matchState.name;
      engine.resume();

      // Assert
      expect(pausedName, 'paused');
      expect(engine.matchState.name, 'playing');
      expect(listener.names, [
        'MatchStateChanged',
        'MatchPaused',
        'MatchStateChanged',
        'MatchResumed',
      ]);
    });

    test('should_reject_resume_when_the_match_is_not_paused', () {
      // Arrange
      final engine = _engine()..start();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.resume();

      // Assert
      expect(listener.names, ['MoveRejected']);
    });

    test(
      'should_reject_a_nested_play_without_a_second_rejection_when_listener_replays',
      () {
        // Arrange
        final engine = _engine()..start();
        final listener = FakeRecordingListener();
        final seenStates = <String>[];
        bool? nestedResult;
        var replayed = false;
        listener.onEachEvent = (event) {
          if (event.name == 'FakeEvent' && !replayed) {
            replayed = true;
            seenStates.add(engine.matchState.name);
            nestedResult = engine.play(5);
          }
        };
        engine.subscribe(listener);

        // Act
        final played = engine.play(1);

        // Assert
        expect(seenStates, ['resolving']);
        expect(nestedResult, isFalse);
        expect(played, isTrue);
        expect(engine.state.counter, 1);
        expect(engine.matchState.name, 'playing');
        expect(listener.names, [
          'MatchStateChanged',
          'FakeEvent',
          'PointsScored',
          'MatchStateChanged',
        ]);
      },
    );
  });

  group('GameEngine re-entrancy and failures', () {
    test('should_reject_a_nested_play_and_keep_the_redo_when_redoing', () {
      // Rule: APP-08.
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo();
      final listener = FakeRecordingListener();
      bool? nested;
      listener.onEachEvent = (event) {
        if (event.name == 'StateRestored') nested = engine.play(5);
      };
      engine.subscribe(listener);

      // Act
      final redone = engine.redo();

      // Assert
      expect(redone, isTrue);
      expect(nested, isFalse);
      expect(engine.state.counter, 3);
      expect(listener.names, ['StateRestored']);
      expect(engine.undoable!.canRedo, isFalse);
      expect(engine.undo(), isTrue);
      expect(engine.state.counter, 0);
    });

    test(
      'should_reject_nested_undo_and_redo_without_event_when_publishing',
      () {
        // Arrange
        final engine = _engine(history: CommandHistory())
          ..start()
          ..play(3)
          ..play(2);
        final listener = FakeRecordingListener();
        final nested = <bool>[];
        listener.onEachEvent = (event) {
          nested
            ..add(engine.undo())
            ..add(engine.redo());
        };
        engine.subscribe(listener);

        // Act
        engine.play(1);

        // Assert
        expect(nested, List.filled(8, false));
        expect(listener.names, [
          'MatchStateChanged',
          'FakeEvent',
          'PointsScored',
          'MatchStateChanged',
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
        final timer = MatchTimer(clock);
        final history = CommandHistory();
        final engine = GameEngine<FakeCell, int, FakeState>(
          _FakeExpiringRules(FakeRules(), clock, const Duration(seconds: 10)),
          FakeState(),
          initial: const MenuState<FakeCell, int, FakeState>(),
          random: SeededRandom(1),
          moveCounter: MoveCounter(),
          history: history,
          timer: timer,
        )..start();
        engine
          ..play(3)
          ..undo();
        final listener = FakeRecordingListener();
        engine.subscribe(listener);
        clock.time = const Duration(seconds: 11);

        // Act
        final redone = engine.redo();

        // Assert: the rules evaluate the restored state; they play no turn.
        expect(redone, isTrue);
        expect(listener.names, [
          'MatchStateChanged',
          'StateRestored',
          'MatchLost',
        ]);
        expect(engine.matchState.name, 'game over');
        expect(history.canRedo, isFalse);
        expect(engine.state.counter, 3);
      },
    );

    test('should_end_the_match_when_a_rejected_play_evaluates_as_lost', () {
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock);
      final engine = GameEngine<FakeCell, int, FakeState>(
        _FakeExpiringRules(FakeRules(), clock, const Duration(seconds: 10)),
        FakeState(),
        initial: const MenuState<FakeCell, int, FakeState>(),
        random: SeededRandom(1),
        moveCounter: MoveCounter(),
        timer: timer,
      )..start();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);
      clock.time = const Duration(seconds: 11);

      // Act
      final played = engine.play(1);

      // Assert
      expect(played, isFalse);
      expect(listener.names, [
        'MatchStateChanged',
        'MoveRejected',
        'MatchStateChanged',
        'MatchLost',
      ]);
      expect(engine.matchState.name, 'game over');
    });

    test('should_keep_the_move_and_the_victory_when_a_listener_throws', () {
      // Arrange
      final history = CommandHistory();
      final engine = _engine(history: history, state: FakeState(counter: 9))
        ..start();
      final listener = FakeRecordingListener()
        ..onEachEvent = (event) => throw StateError('listener failed');
      engine.subscribe(listener);

      // Act / Assert
      expect(() => engine.play(1), throwsStateError);
      expect(engine.state.counter, 10);
      expect(engine.matchState.name, 'victory');
      expect(history.canUndo, isTrue);
    });

    test('should_accept_new_actions_when_a_listener_threw_before', () {
      // Arrange
      final engine = _engine()..start();
      final listener = FakeRecordingListener()
        ..onEachEvent = (event) => throw StateError('listener failed');
      engine.subscribe(listener);
      try {
        engine.play(2);
      } on StateError {
        // The failing listener makes this first play throw.
      }
      engine.unsubscribe(listener);

      // Act
      final played = engine.play(1);

      // Assert
      expect(played, isTrue);
      expect(engine.state.counter, 3);
    });

    test('should_not_recurse_when_a_listener_plays_on_every_rejection', () {
      // Arrange
      final engine = _engine()..start();
      final listener = FakeRecordingListener();
      final nested = <bool>[];
      listener.onEachEvent = (event) {
        if (event.name == 'MoveRejected') nested.add(engine.play(0));
      };
      engine.subscribe(listener);

      // Act
      final played = engine.play(0);

      // Assert
      expect(played, isFalse);
      expect(nested, [false]);
      expect(listener.names, [
        'MatchStateChanged',
        'MoveRejected',
        'MatchStateChanged',
      ]);
    });
  });

  group('GameEngine moves', () {
    test('should_apply_the_move_and_publish_rule_events_when_accepted', () {
      // Arrange
      final engine = _engine()..start();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final played = engine.play(3);

      // Assert
      expect(played, isTrue);
      expect(engine.state.counter, 3);
      expect(engine.state.score, 3);
      expect(listener.names, [
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchStateChanged',
      ]);
    });

    test('should_keep_state_and_publish_rejection_when_move_is_invalid', () {
      // Arrange
      final engine = _engine(state: FakeState(counter: 2))..start();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final played = engine.play(0);

      // Assert
      expect(played, isFalse);
      expect(engine.state.counter, 2);
      expect(listener.names, [
        'MatchStateChanged',
        'MoveRejected',
        'MatchStateChanged',
      ]);
      expect(
        listener.events.whereType<MoveRejected>().single.reason,
        'zero is not a move',
      );
      expect(engine.matchState.name, 'playing');
    });

    test('should_return_a_copy_when_the_state_is_copied', () {
      // Rule: PAT-04.
      // Arrange
      final engine = _engine()..start();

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
        final engine = _engine(state: initial)..start();

        // Act
        engine.play(4);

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
        ..start()
        ..play(1)
        ..pause();

      // Assert
      expect(a.names, [
        'MatchStateChanged',
        'MatchStarted',
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchStateChanged',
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
      engine.start();

      // Act
      engine.unsubscribe(listener);
      engine.play(1);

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
      engine.start();

      // Assert
      expect(listener.names, ['MatchStateChanged', 'MatchStarted']);
    });
  });

  group('GameEngine undo and redo', () {
    test('should_have_no_undoable_when_there_is_no_history', () {
      // Arrange
      final engine = _engine()..start();

      // Act
      final undone = engine.undo();

      // Assert
      expect(engine.undoable, isNull);
      expect(undone, isFalse);
    });

    test('should_restore_exact_state_and_publish_when_undone', () {
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..start()
        ..play(3)
        ..play(2);
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final undone = engine.undo();

      // Assert
      expect(undone, isTrue);
      expect(engine.state.counter, 3);
      expect(engine.state.score, 3);
      expect(listener.events.single, isA<StateRestored>());
      expect((listener.events.single as StateRestored).wasUndo, isTrue);
    });

    test('should_restore_the_move_and_publish_when_redone', () {
      // Rule: PAT-11, APP-08.
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final redone = engine.redo();

      // Assert
      expect(redone, isTrue);
      expect(engine.state.counter, 3);
      expect(engine.state.score, 3);
      expect(listener.names, ['StateRestored']);
    });

    test('should_forget_the_redo_when_a_new_move_is_played', () {
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo()
        ..play(1);

      // Act
      final redone = engine.redo();

      // Assert
      expect(redone, isFalse);
      expect(engine.state.counter, 1);
    });

    test('should_undo_only_one_move_when_max_depth_is_one', () {
      // Arrange
      final engine = _engine(history: CommandHistory(maxDepth: 1))
        ..start()
        ..play(3)
        ..play(2);

      // Act
      final first = engine.undo();
      final second = engine.undo();

      // Assert
      expect(first, isTrue);
      expect(second, isFalse);
      expect(engine.state.counter, 3);
    });

    test('should_not_record_a_rejected_move_when_history_is_present', () {
      // Arrange
      final history = CommandHistory();
      final engine = _engine(history: history)
        ..start()
        ..play(0);

      // Act
      final canUndo = engine.undoable!.canUndo;

      // Assert
      expect(canUndo, isFalse);
    });

    test('should_return_to_playing_when_undo_follows_a_loss', () {
      // Arrange
      final engine =
          _engine(history: CommandHistory(), state: FakeState(counter: -4))
            ..start()
            ..play(-1);

      // Act
      final undone = engine.undo();

      // Assert
      expect(undone, isTrue);
      expect(engine.matchState.name, 'playing');
      expect(engine.state.counter, -4);
    });

    test('should_return_to_playing_when_undo_follows_a_win', () {
      // Rule: APP-08, PAT-12.
      // Arrange
      final engine =
          _engine(history: CommandHistory(), state: FakeState(counter: 9))
            ..start()
            ..play(1);

      // Act
      final undone = engine.undo();

      // Assert
      expect(undone, isTrue);
      expect(engine.matchState.name, 'playing');
      expect(engine.state.counter, 9);
    });

    test('should_return_to_game_over_when_redo_restores_the_losing_move', () {
      // Rule: APP-08, PAT-12.
      // Arrange
      final engine =
          _engine(history: CommandHistory(), state: FakeState(counter: -4))
            ..start()
            ..play(-1)
            ..undo();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final redone = engine.redo();

      // Assert
      expect(redone, isTrue);
      expect(engine.matchState.name, 'game over');
      expect(listener.names, [
        'MatchStateChanged',
        'StateRestored',
        'MatchLost',
      ]);
    });

    test('should_reject_undo_when_the_match_is_paused', () {
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..start()
        ..play(1)
        ..pause();

      // Act
      final undone = engine.undoable!.undo();

      // Assert
      expect(undone, isFalse);
      expect(engine.state.counter, 1);
    });
    test('should_announce_the_undo_when_it_comes_through_the_undoable', () {
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..start()
        ..play(3);
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final undone = engine.undoable!.undo();

      // Assert
      expect(undone, isTrue);
      expect(engine.state.counter, 0);
      expect(listener.names, ['StateRestored']);
    });

    test('should_not_run_the_rules_when_a_move_is_redone', () {
      // Rule: PAT-11.
      // Arrange
      final log = <String>[];
      final engine =
          GameEngine<FakeCell, int, FakeState>(
              FakeRules(log),
              FakeState(),
              initial: const MenuState<FakeCell, int, FakeState>(),
              random: SeededRandom(1),
              moveCounter: MoveCounter(),
              timer: MatchTimer(FakeClock()),
              history: CommandHistory(),
            )
            ..start()
            ..play(3)
            ..undo();
      log.clear();

      // Act
      final redone = engine.redo();

      // Assert: no turn step runs; only the outcome is evaluated again.
      expect(redone, isTrue);
      expect(log, ['evaluate']);
    });

    test('should_restore_the_state_and_the_next_draw_when_undo_is_redone', () {
      // Rule: PAT-11, APP-08.
      // Arrange: the rules draw one number on every move.
      final random = SeededRandom(5);
      final engine =
          GameEngine<FakeCell, int, FakeState>(
              FakeRules(null, null, random),
              FakeState(),
              initial: const MenuState<FakeCell, int, FakeState>(),
              random: random,
              moveCounter: MoveCounter(),
              timer: MatchTimer(FakeClock()),
              history: CommandHistory(),
            )
            ..start()
            ..play(3);
      final played = engine.copyState();
      final nextDraw = random.clone().nextUint32();
      engine.undo();

      // Act
      engine.redo();

      // Assert
      expect(engine.state.counter, played.counter);
      expect(engine.state.score, played.score);
      expect(random.nextUint32(), nextDraw);
    });

    test('should_rewind_the_generator_when_a_move_is_rejected', () {
      // Rule: PAT-11.
      // Arrange: validate draws one number, then refuses the zero move.
      final random = SeededRandom(5);
      final engine = GameEngine<FakeCell, int, FakeState>(
        FakeRules(null, null, random),
        FakeState(),
        initial: const MenuState<FakeCell, int, FakeState>(),
        random: random,
        moveCounter: MoveCounter(),
        timer: MatchTimer(FakeClock()),
      )..start();
      final nextDraw = random.clone().nextUint32();

      // Act
      final played = engine.play(0);

      // Assert
      expect(played, isFalse);
      expect(random.nextUint32(), nextDraw);
    });

    test('should_redo_when_a_rejected_move_follows_an_undo', () {
      // Rule: APP-08.
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo()
        ..play(0);

      // Act
      final redone = engine.redo();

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
        final engine = GameEngine<FakeCell, int, FakeState>(
          _FakeScoreTargetRules(
            BonusMultiplierScoring<FakeState>(
              const _FakeFixedScoring(3),
              factor: 2,
              when: (before, after, events) => true,
            ),
            6,
          ),
          FakeState(),
          initial: const MenuState<FakeCell, int, FakeState>(),
          random: SeededRandom(1),
          moveCounter: MoveCounter(),
          timer: MatchTimer(FakeClock()),
        )..start();

        // Act
        engine.play(3);

        // Assert
        expect(engine.state.score, 6);
        expect(engine.matchState.name, 'victory');
      },
    );

    test('should_announce_the_points_after_the_bonus_when_a_move_scores', () {
      // Arrange: 3 points doubled to 6, on a score of 10.
      final engine = GameEngine<FakeCell, int, FakeState>(
        FakeRules(
          null,
          BonusMultiplierScoring<FakeState>(
            const _FakeFixedScoring(3),
            factor: 2,
            when: (before, after, events) => true,
          ),
        ),
        FakeState(score: 10),
        initial: const MenuState<FakeCell, int, FakeState>(),
        random: SeededRandom(1),
        moveCounter: MoveCounter(),
        timer: MatchTimer(FakeClock()),
      )..start();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      engine.play(3);

      // Assert
      final scored = listener.events.whereType<PointsScored>().single;
      expect(scored.points, 6);
      expect(scored.score, 16);
      expect(engine.state.score, 16);
    });

    test('should_not_announce_points_when_an_accepted_move_scores_none', () {
      // Arrange
      final engine = GameEngine<FakeCell, int, FakeState>(
        FakeRules(null, const _FakeFixedScoring(0)),
        FakeState(),
        initial: const MenuState<FakeCell, int, FakeState>(),
        random: SeededRandom(1),
        moveCounter: MoveCounter(),
        timer: MatchTimer(FakeClock()),
      )..start();
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      final played = engine.play(3);

      // Assert
      expect(played, isTrue);
      expect(listener.names, contains('FakeEvent'));
      expect(listener.names, isNot(contains('PointsScored')));
      expect(engine.state.score, 0);
    });

    test('should_add_the_points_once_when_a_move_is_redone', () {
      // Arrange
      final engine = _engine(history: CommandHistory())
        ..start()
        ..play(3)
        ..undo();

      // Act
      engine.redo();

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
      final random = SeededRandom(9);
      final engine = GameEngine<FakeCell, int, FakeState>(
        FakeRules(),
        FakeState(),
        initial: const MenuState<FakeCell, int, FakeState>(),
        random: random,
        moveCounter: MoveCounter(),
        timer: MatchTimer(FakeClock()),
      );
      final memento = engine.capture();
      final first = random.nextUint32();

      // Act
      engine.restore(memento);

      // Assert
      expect(random.nextUint32(), first);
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
      final timer = MatchTimer(clock);
      final engine = _engine(timer: timer)..start();

      // Act
      clock.time = const Duration(seconds: 5);
      engine.pause();
      clock.time = const Duration(seconds: 50);
      engine.resume();
      clock.time = const Duration(seconds: 52);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 7));
    });

    test('should_stop_the_time_when_the_match_is_won', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock);
      final engine = _engine(timer: timer)..start();
      clock.time = const Duration(seconds: 5);

      // Act
      engine.play(10);
      clock.time = const Duration(seconds: 40);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 5));
    });

    test('should_stop_the_time_when_the_match_is_lost', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock);
      final engine = _engine(timer: timer)..start();
      clock.time = const Duration(seconds: 5);

      // Act
      engine.play(-5);
      clock.time = const Duration(seconds: 40);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 5));
    });
  });

  group('GameEngine move counter', () {
    test('should_count_one_move_when_a_move_is_accepted', () {
      // Rule: FIT-10.
      // Arrange
      final moves = MoveCounter();
      final engine = _engine(moveCounter: moves)..start();

      // Act
      engine.play(3);

      // Assert
      expect(moves.moves, 1);
    });

    test('should_not_count_a_move_when_it_is_rejected', () {
      // Rule: FIT-10.
      // Arrange
      final moves = MoveCounter();
      final engine = _engine(moveCounter: moves)..start();

      // Act
      engine.play(0);

      // Assert
      expect(moves.moves, 0);
    });

    test('should_keep_the_count_when_moves_are_undone_and_redone', () {
      // Rule: FIT-10.
      // Arrange
      final moves = MoveCounter();
      final engine = _engine(moveCounter: moves, history: CommandHistory())
        ..start()
        ..play(3)
        ..play(2);

      // Act
      engine
        ..undo()
        ..undo();
      final afterUndo = moves.moves;
      engine.redo();

      // Assert
      expect(afterUndo, 2);
      expect(moves.moves, 2);
    });

    test('should_add_one_when_a_move_is_played_after_an_undo', () {
      // Rule: FIT-10.
      // Arrange
      final moves = MoveCounter();
      final engine = _engine(moveCounter: moves, history: CommandHistory())
        ..start()
        ..play(3)
        ..undo();

      // Act
      engine.play(2);

      // Assert
      expect(moves.moves, 2);
    });
  });

  group('GameEngine time and undo', () {
    test('should_keep_the_time_running_when_a_move_is_undone_and_redone', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock);
      final engine = _engine(timer: timer, history: CommandHistory())..start();
      clock.time = const Duration(seconds: 5);
      engine.play(3);
      clock.time = const Duration(seconds: 8);

      // Act
      engine
        ..undo()
        ..redo();
      clock.time = const Duration(seconds: 10);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 10));
    });
  });

  group('GameEngine delivery', () {
    test(
      'should_be_back_in_playing_when_listeners_hear_an_undo_from_a_loss',
      () {
        // Arrange: a loss at -5, then undo (Q-6).
        final engine = _engine(history: CommandHistory())
          ..start()
          ..play(-5);
        final heard = <String>[];
        final listener = FakeRecordingListener()
          ..onEachEvent = (_) => heard.add(engine.matchState.name);
        engine.subscribe(listener);

        // Act
        engine.undo();

        // Assert
        expect(listener.names, ['MatchStateChanged', 'StateRestored']);
        expect(heard, ['playing', 'playing']);
      },
    );

    test('should_deliver_every_event_when_a_listener_throws', () {
      // Arrange
      final engine = _engine(state: FakeState(counter: 8))..start();
      final failing = FakeRecordingListener()
        ..onEachEvent = (_) => throw StateError('listener failed');
      final recorder = FakeRecordingListener();
      engine
        ..subscribe(failing)
        ..subscribe(recorder);

      // Act
      void play() => engine.play(2);

      // Assert: the error still surfaces, after everyone heard everything.
      expect(play, throwsStateError);
      expect(failing.names, [
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchStateChanged',
        'MatchWon',
      ]);
      expect(recorder.names, failing.names);
      expect(engine.matchState.name, 'victory');
    });
  });
}
