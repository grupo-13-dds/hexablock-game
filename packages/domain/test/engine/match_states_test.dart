import 'package:domain/engine/commands/i_command_history.dart';
import 'package:domain/engine/commands/no_history.dart';
import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/events/match_state_changed.dart';
import 'package:domain/engine/events/match_started.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/match_action.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/states/paused_state.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/engine/states/resolving_state.dart';
import 'package:domain/engine/states/victory_state.dart';
import 'package:domain/engine/turn_result.dart';
import 'package:domain/engine/validation.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:test/test.dart';

import 'fake_game.dart';
import 'fakes.dart';

typedef _State = IMatchState<FakeCell, int, FakeState>;

/// An engine whose match starts in [state], with a listener attached.
(GameEngine<FakeCell, int, FakeState>, FakeRecordingListener) _engineIn(
  _State state, {
  ICommandHistory history = const NoHistory(),
  IGameRules<FakeCell, int, FakeState>? rules,
}) {
  final engine = GameEngine<FakeCell, int, FakeState>(
    rules ?? FakeRules(),
    FakeState(),
    random: SeededRandom(1),
    moveCounter: MoveCounter(),
    timer: MatchTimer(FakeClock()),
    history: history,
    initial: state,
  );
  final listener = FakeRecordingListener();
  engine.subscribe(listener);
  return (engine, listener);
}

/// The reasons of the `MoveRejected` events in [events].
List<String> _reasons(List<Object> events) => [
  for (final event in events.whereType<MoveRejected>()) event.reason,
];

void main() {
  group('MenuState', () {
    test('should_start_the_clock_and_play_when_started', () {
      // Rule: PAT-12.
      // Arrange
      final ctx = FakeMatchContext();

      // Act
      final transition = const MenuState<FakeCell, int, FakeState>().handle(
        ctx,
        const StartMatch(),
      );

      // Assert
      expect(transition.next, isA<PlayingState<FakeCell, int, FakeState>>());
      expect(transition.events.single, isA<MatchStarted>());
      expect(ctx.timer.calls, ['start']);
    });
  });

  group('PlayingState', () {
    test('should_refuse_an_invalid_move_without_changing_the_state', () {
      // Rule: PAT-12.
      // Arrange
      final ctx = FakeMatchContext(state: FakeState(counter: 2));

      // Act
      final transition = const PlayingState<FakeCell, int, FakeState>().handle(
        ctx,
        const PlayMove(0),
      );

      // Assert
      expect(transition.handOver, isFalse);
      expect(transition.next, isNull);
      expect(transition.result.accepted, isFalse);
      expect(transition.result.reason, 'zero is not a move');
      expect(_reasons(transition.events), ['zero is not a move']);
      expect(ctx.state.counter, 2);
    });

    test('should_hand_a_valid_move_over_to_resolving_when_played', () {
      // Rule: PAT-12.
      // Arrange
      final ctx = FakeMatchContext();

      // Act
      final transition = const PlayingState<FakeCell, int, FakeState>().handle(
        ctx,
        const PlayMove(1),
      );

      // Assert
      expect(transition.handOver, isTrue);
      expect(transition.next, isA<ResolvingState<FakeCell, int, FakeState>>());
      expect(ctx.state.counter, 0);
    });

    test('should_refuse_undo_and_redo_when_there_is_no_history', () {
      // Rule: LIN-10, PAT-12.
      // Arrange
      final ctx = FakeMatchContext();
      const playing = PlayingState<FakeCell, int, FakeState>();

      // Act
      final results = [
        playing.handle(ctx, const UndoMove()),
        playing.handle(ctx, const RedoMove()),
      ];

      // Assert: refused, staying in playing.
      expect([for (final t in results) t.result.accepted], [false, false]);
      expect([for (final t in results) t.next], [null, null]);
    });

    test('should_refuse_undo_and_redo_when_there_is_nothing_to_take_back', () {
      // Rule: APP-08, PAT-12.
      // Arrange
      final history = FakeCommandHistory();
      final ctx = FakeMatchContext(history: history);
      const playing = PlayingState<FakeCell, int, FakeState>();

      // Act
      final results = [
        playing.handle(ctx, const UndoMove()),
        playing.handle(ctx, const RedoMove()),
      ];

      // Assert
      expect(
        [for (final t in results) t.result.reason],
        ['there is nothing to undo', 'there is nothing to redo'],
      );
      expect(history.calls, isEmpty);
    });

    test('should_hand_undo_and_redo_over_when_the_history_can_do_them', () {
      // Rule: APP-08, PAT-12.
      // Arrange
      final history = FakeCommandHistory(canUndo: true, canRedo: true);
      final ctx = FakeMatchContext(history: history);
      const playing = PlayingState<FakeCell, int, FakeState>();

      // Act
      final results = [
        playing.handle(ctx, const UndoMove()),
        playing.handle(ctx, const RedoMove()),
      ];

      // Assert
      expect([for (final t in results) t.handOver], [true, true]);
      expect(history.calls, isEmpty);
    });

    test('should_stop_the_clock_and_pause_when_paused', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final ctx = FakeMatchContext();

      // Act
      final transition = const PlayingState<FakeCell, int, FakeState>().handle(
        ctx,
        const PauseMatch(),
      );

      // Assert
      expect(transition.next, isA<PausedState<FakeCell, int, FakeState>>());
      expect(ctx.timer.calls, ['pause']);
    });
  });

  group('PausedState', () {
    test('should_restart_the_clock_and_play_when_resumed', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final ctx = FakeMatchContext();

      // Act
      final transition = const PausedState<FakeCell, int, FakeState>().handle(
        ctx,
        const ResumeMatch(),
      );

      // Assert
      expect(transition.next, isA<PlayingState<FakeCell, int, FakeState>>());
      expect(ctx.timer.calls, ['resume']);
    });
  });

  group('ResolvingState', () {
    for (final (move, outcome, phase) in [
      (1, Outcome.playing, MatchPhase.playing),
      (10, Outcome.won, MatchPhase.victory),
      (-5, Outcome.lost, MatchPhase.gameOver),
    ]) {
      test('should_run_the_move_and_pick_the_phase_when_${outcome.name}', () {
        // Rule: PAT-11, PAT-12.
        // Arrange: a real engine is the context, so the move can be saved.
        final (engine, _) = _engineIn(
          const ResolvingState<FakeCell, int, FakeState>(),
        );

        // Act
        final transition = const ResolvingState<FakeCell, int, FakeState>()
            .handle(engine, PlayMove(move));

        // Assert
        expect(transition.result.accepted, isTrue);
        expect(transition.next?.phase, phase);
        expect(engine.state.counter, move);
      });
    }

    test('should_restore_the_move_and_announce_when_undo_is_resolved', () {
      // Rule: APP-08, PAT-11.
      // Arrange
      final (engine, _) = _engineIn(
        const PlayingState<FakeCell, int, FakeState>(),
        history: CommandHistory(),
      );
      engine.dispatch(PlayMove(3));

      // Act
      final transition = const ResolvingState<FakeCell, int, FakeState>()
          .handle(engine, const UndoMove());

      // Assert
      expect(engine.state.counter, 0);
      expect(transition.next?.phase, MatchPhase.playing);
      expect(
        transition.events.whereType<StateRestored>().single.wasUndo,
        isTrue,
      );
    });

    test('should_restore_the_move_and_announce_when_redo_is_resolved', () {
      // Rule: APP-08, PAT-11.
      // Arrange
      final (engine, _) = _engineIn(
        const PlayingState<FakeCell, int, FakeState>(),
        history: CommandHistory(),
      );
      engine
        ..dispatch(PlayMove(3))
        ..dispatch(const UndoMove());

      // Act
      final transition = const ResolvingState<FakeCell, int, FakeState>()
          .handle(engine, const RedoMove());

      // Assert
      expect(engine.state.counter, 3);
      expect(transition.next?.phase, MatchPhase.playing);
      expect(
        transition.events.whereType<StateRestored>().single.wasUndo,
        isFalse,
      );
    });

    test('should_run_the_clock_when_an_undo_lands_in_playing', () {
      // Rule: FIT-11.
      // Arrange
      final ctx = FakeMatchContext(history: FakeCommandHistory(canUndo: true));

      // Act
      const ResolvingState<FakeCell, int, FakeState>().handle(
        ctx,
        const UndoMove(),
      );

      // Assert
      expect(ctx.timer.calls, ['resume']);
    });

    test('should_stop_the_clock_and_announce_the_win_when_a_redo_wins', () {
      // Rule: FIT-11, PAT-12.
      // Arrange: the fake history changes nothing; the state is already won.
      final ctx = FakeMatchContext(
        state: FakeState(counter: 10),
        history: FakeCommandHistory(canRedo: true),
      );

      // Act
      final transition = const ResolvingState<FakeCell, int, FakeState>()
          .handle(ctx, const RedoMove());

      // Assert
      expect(transition.next, isA<VictoryState<FakeCell, int, FakeState>>());
      expect(transition.events.last, isA<MatchWon>());
      expect(ctx.timer.calls, ['pause']);
    });

    test(
      'should_go_back_to_playing_rejected_when_the_rules_refuse_the_move',
      () {
        // Rule: PAT-12.
        // Arrange: the safety net; playing would have refused this move first.
        final (engine, _) = _engineIn(
          const ResolvingState<FakeCell, int, FakeState>(),
        );

        // Act
        final transition = const ResolvingState<FakeCell, int, FakeState>()
            .handle(engine, const PlayMove(0));

        // Assert
        expect(transition.next, isA<PlayingState<FakeCell, int, FakeState>>());
        expect(transition.result.reason, 'zero is not a move');
        expect(_reasons(transition.events), ['zero is not a move']);
      },
    );

    test('should_go_back_to_playing_when_the_rules_throw', () {
      // Rule: PAT-12.
      // Arrange
      final (engine, listener) = _engineIn(
        const PlayingState<FakeCell, int, FakeState>(),
        rules: _FakeThrowingRules(),
      );

      // Act
      void play() => engine.dispatch(const PlayMove(1));

      // Assert
      expect(play, throwsStateError);
      expect(engine.phase, MatchPhase.playing);
      expect(
        [
          for (final e in listener.events.whereType<MatchStateChanged>())
            e.phase,
        ],
        [MatchPhase.resolving, MatchPhase.playing],
      );
    });
  });

  group('VictoryState and GameOverState', () {
    for (final state in <_State>[
      const VictoryState<FakeCell, int, FakeState>(),
      const GameOverState<FakeCell, int, FakeState>(),
    ]) {
      test(
        'should_refuse_all_six_actions_when_${state.phase.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}')}',
        () {
          // Rule: MRG-10, PAT-12.
          // Arrange: a history that could undo and redo.
          final ctx = FakeMatchContext(
            history: FakeCommandHistory(canUndo: true, canRedo: true),
          );
          const actions = <MatchAction<int>>[
            StartMatch(),
            PlayMove(1),
            UndoMove(),
            RedoMove(),
            PauseMatch(),
            ResumeMatch(),
          ];

          // Act
          final transitions = [
            for (final action in actions) state.handle(ctx, action),
          ];

          // Assert
          expect(
            [for (final t in transitions) t.result.accepted],
            [for (final _ in actions) false],
          );
          expect(
            [for (final t in transitions) t.next],
            [for (final _ in actions) null],
          );
          expect(
            [for (final a in actions) state.allows(ctx, a)],
            [for (final _ in actions) false],
          );
        },
      );
    }
  });

  // The state × action table (the contract, from the member's decision of
  // 2026-11-09). "handed over" means the state returns
  // `Transition.handOver(ResolvingState())`; "accepted" means it does the
  // work itself; "refused" means a rejected result with a `MoveRejected`.
  // Playing hands a play over only when the rules validate it, and an undo
  // or a redo only when the history can do it (both can here).
  //
  // | State     | StartMatch | PlayMove    | UndoMove    | RedoMove    | PauseMatch | ResumeMatch |
  // |-----------|------------|-------------|-------------|-------------|------------|-------------|
  // | menu      | accepted   | refused     | refused     | refused     | refused    | refused     |
  // | playing   | refused    | handed over | handed over | handed over | accepted   | refused     |
  // | paused    | refused    | refused     | refused     | refused     | refused    | accepted    |
  // | resolving | refused    | accepted    | accepted    | accepted    | refused    | refused     |
  // | victory   | refused    | refused     | refused     | refused     | refused    | refused     |
  // | game over | refused    | refused     | refused     | refused     | refused    | refused     |
  //
  // `allows` is true exactly where a cell reads "accepted" or "handed over",
  // except in resolving, where it is always false: an action reaches
  // resolving only through a hand-over, never as a request.
  group('State × action table', () {
    const accepted = 'accepted';
    const handedOver = 'handed over';
    const refused = 'refused';
    const actions = <MatchAction<int>>[
      StartMatch(),
      PlayMove(1),
      UndoMove(),
      RedoMove(),
      PauseMatch(),
      ResumeMatch(),
    ];
    const actionNames = ['start', 'play', 'undo', 'redo', 'pause', 'resume'];
    final table = <_State, List<String>>{
      const MenuState<FakeCell, int, FakeState>(): [
        accepted, refused, refused, refused, refused, refused, //
      ],
      const PlayingState<FakeCell, int, FakeState>(): [
        refused, handedOver, handedOver, handedOver, accepted, refused, //
      ],
      const PausedState<FakeCell, int, FakeState>(): [
        refused, refused, refused, refused, refused, accepted, //
      ],
      const ResolvingState<FakeCell, int, FakeState>(): [
        refused, accepted, accepted, accepted, refused, refused, //
      ],
      const VictoryState<FakeCell, int, FakeState>(): [
        refused, refused, refused, refused, refused, refused, //
      ],
      const GameOverState<FakeCell, int, FakeState>(): [
        refused, refused, refused, refused, refused, refused, //
      ],
    };

    table.forEach((state, expected) {
      for (var i = 0; i < actions.length; i++) {
        final action = actions[i];
        final label = expected[i].replaceAll(' ', '_');
        test(
          'should_be_${label}_when_${state.phase.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}')}_'
          'gets_${actionNames[i]}',
          () {
            // Rule: PAT-12.
            // Arrange: a real engine as the context, with a move to undo and
            // a taken-back move to redo.
            final history = CommandHistory();
            final (engine, _) = _engineIn(state, history: history);
            history
              ..run(MoveCommand<FakeCell, int, FakeState>(engine, 1))
              ..run(MoveCommand<FakeCell, int, FakeState>(engine, 1))
              ..undo();
            final allowed = state.allows(engine, action);

            // Act
            final transition = state.handle(engine, action);

            // Assert
            final outcome = transition.handOver
                ? handedOver
                : transition.result.accepted
                ? accepted
                : refused;
            expect(outcome, expected[i]);
            expect(allowed, expected[i] != refused && state is! ResolvingState);
          },
        );
      }
    });
  });

  group('Engine transitions', () {
    test('should_announce_the_new_phase_before_the_turn_when_won', () {
      // Rule: PAT-10, PAT-12.
      // Arrange
      final (engine, listener) = _engineIn(
        const PlayingState<FakeCell, int, FakeState>(),
      );
      engine.dispatch(PlayMove(8));
      listener.events.clear();
      final heard = <MatchPhase>[];
      listener.onEachEvent = (_) => heard.add(engine.phase);

      // Act
      engine.dispatch(const PlayMove(2));

      // Assert
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchWon',
      ]);
      expect(heard, [
        MatchPhase.resolving,
        MatchPhase.victory,
        MatchPhase.victory,
        MatchPhase.victory,
        MatchPhase.victory,
      ]);
    });

    test('should_end_in_the_receiving_state_when_a_fake_state_hands_over', () {
      // Rule: PAT-12.
      // Arrange: two fake states on the menu and playing phases; the first
      // hands the action over to the second, which accepts it.
      final second = FakeHandOverState(MatchPhase.playing);
      final first = FakeHandOverState(MatchPhase.menu, next: second);
      final (engine, listener) = _engineIn(first);

      // Act
      final result = engine.dispatch(const StartMatch());

      // Assert
      expect(result.accepted, isTrue);
      expect(engine.phase, second.phase);
      expect(first.requests.single, isA<StartMatch>());
      expect(second.requests.single, isA<StartMatch>());
      expect(
        (listener.events.single as MatchStateChanged).phase,
        MatchPhase.playing,
      );
    });

    test('should_throw_and_go_back_when_a_state_hands_over_twice_in_a_row', () {
      // Rule: PAT-12.
      // Arrange
      final third = FakeHandOverState(MatchPhase.paused);
      final second = FakeHandOverState(MatchPhase.playing, next: third);
      final first = FakeHandOverState(MatchPhase.menu, next: second);
      final (engine, listener) = _engineIn(first);

      // Act
      void start() => engine.dispatch(const StartMatch());

      // Assert
      expect(start, throwsStateError);
      expect(engine.phase, first.phase);
      expect(third.requests, isEmpty);
      expect(
        [
          for (final e in listener.events.whereType<MatchStateChanged>())
            e.phase,
        ],
        [MatchPhase.playing, MatchPhase.menu],
      );
    });

    test('should_refuse_without_events_when_asked_while_announcing', () {
      // Rule: PAT-10.
      // Arrange
      final (engine, listener) = _engineIn(
        const PlayingState<FakeCell, int, FakeState>(),
      );
      final nested = <bool>[];
      listener.onEachEvent = (_) =>
          nested.add(engine.dispatch(const PlayMove(1)).accepted);

      // Act
      engine.dispatch(const PlayMove(1));

      // Assert
      expect(nested, everyElement(isFalse));
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
      ]);
    });
  });
}

/// Rules that fail on every move, to drive the engine through a crash.
final class _FakeThrowingRules implements IGameRules<FakeCell, int, FakeState> {
  @override
  Validation validate(FakeState state, int move) => const Validation.accepted();

  @override
  TurnResult<FakeState> takeTurn(FakeState state, int move) =>
      throw StateError('the rules failed');

  @override
  Outcome evaluate(FakeState state) => Outcome.playing;
}
