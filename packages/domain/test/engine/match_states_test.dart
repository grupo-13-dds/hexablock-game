import 'package:domain/engine/commands/i_command_history.dart';
import 'package:domain/engine/commands/no_history.dart';
import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/match_state_changed.dart';
import 'package:domain/engine/events/match_started.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_match_timer.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/match_actions.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/states/paused_state.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/engine/states/resolving_state.dart';
import 'package:domain/engine/states/victory_state.dart';
import 'package:domain/engine/turn_result.dart';
import 'package:domain/engine/validation.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:test/test.dart';

import 'fake_game.dart';
import 'fakes.dart';

typedef _State = IMatchState<FakeCell, int, FakeState>;

/// An engine whose match starts in [state], heard by [listener].
GameEngine<FakeCell, int, FakeState> _engineIn(
  _State state,
  FakeRecordingListener listener, {
  ICommandHistory history = const NoHistory(),
}) => GameEngine<FakeCell, int, FakeState>(
  FakeRules(),
  FakeState(),
  random: SeededRandom(1),
  moveCounter: MoveCounter(),
  timer: MatchTimer(FakeClock()),
  history: history,
  listenerErrors: FakeListenerErrorSink.expectingNone(),
  initial: state,
)..subscribe(listener);

/// An engine in the menu whose clock is [timer].
GameEngine<FakeCell, int, FakeState> _engineTimedBy(IMatchTimer timer) =>
    GameEngine<FakeCell, int, FakeState>(
      FakeRules(),
      FakeState(),
      random: SeededRandom(1),
      moveCounter: MoveCounter(),
      timer: timer,
      history: const NoHistory(),
      listenerErrors: FakeListenerErrorSink.expectingNone(),
      initial: const MenuState(),
    );

/// The reasons of the `MoveRejected` events in [events].
List<String> _reasons(List<IDomainEvent> events) => [
  for (final event in events.whereType<MoveRejected>()) event.reason,
];

/// The phases announced by the `MatchStateChanged` events in [events].
List<MatchPhase> _phases(List<IDomainEvent> events) => [
  for (final event in events.whereType<MatchStateChanged>()) event.phase,
];

/// [name] in snake case, for a test name.
String _snake(String name) => name
    .replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}')
    .replaceFirst(RegExp('^_'), '');

void main() {
  group('MenuState', () {
    test('should_move_to_playing_and_announce_when_started', () {
      // Rule: PAT-12.
      // Arrange
      final ctx = FakeMatchContext();

      // Act
      final result = const MenuState<FakeCell, int, FakeState>().handle(
        ctx,
        const StartMatch(),
      );

      // Assert
      expect(result.accepted, isTrue);
      expect(result.reason, 'accepted');
      expect(ctx.current, isA<PlayingState<FakeCell, int, FakeState>>());
      expect(_phases(ctx.events), [MatchPhase.playing]);
      expect(ctx.events.last, isA<MatchStarted>());
    });
  });

  group('PlayingState', () {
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
      expect([for (final r in results) r.accepted], [false, false]);
      expect(_phases(ctx.events), isEmpty);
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
        [for (final r in results) r.reason],
        ['no move to undo', 'no move to redo'],
      );
      expect(_reasons(ctx.events), ['no move to undo', 'no move to redo']);
      expect(history.calls, isEmpty);
    });

    test('should_resolve_undo_and_redo_when_the_history_can_do_them', () {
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

      // Assert: each one passes through resolving and lands in playing.
      expect([for (final r in results) r.accepted], [true, true]);
      expect(history.calls, ['undo', 'redo']);
      expect(_phases(ctx.events), [
        MatchPhase.resolving,
        MatchPhase.playing,
        MatchPhase.resolving,
        MatchPhase.playing,
      ]);
    });

    test('should_move_to_paused_and_announce_when_paused', () {
      // Rule: PAT-12.
      // Arrange
      final ctx = FakeMatchContext();

      // Act
      final result = const PlayingState<FakeCell, int, FakeState>().handle(
        ctx,
        const PauseMatch(),
      );

      // Assert
      expect(result.accepted, isTrue);
      expect(ctx.current, isA<PausedState<FakeCell, int, FakeState>>());
      expect(_phases(ctx.events), [MatchPhase.paused]);
    });
  });

  group('PausedState', () {
    test('should_move_to_playing_and_announce_when_resumed', () {
      // Rule: PAT-12.
      // Arrange
      final ctx = FakeMatchContext();

      // Act
      final result = const PausedState<FakeCell, int, FakeState>().handle(
        ctx,
        const ResumeMatch(),
      );

      // Assert
      expect(result.accepted, isTrue);
      expect(ctx.current, isA<PlayingState<FakeCell, int, FakeState>>());
      expect(_phases(ctx.events), [MatchPhase.playing]);
    });
  });

  group('ResolvingState', () {
    test('should_run_the_move_and_stay_in_play_when_the_match_goes_on', () {
      // Rule: PAT-11, PAT-12.
      // Arrange: a real engine is the context, so the move can be saved.
      final listener = FakeRecordingListener();
      final engine = _engineIn(const PlayingState(), listener);

      // Act
      final result = const ResolvingState<FakeCell, int, FakeState>()
          .resolvePlay(engine, 1);

      // Assert
      expect(result.accepted, isTrue);
      expect(engine.phase, MatchPhase.playing);
      expect(engine.state.counter, 1);
      expect(_phases(listener.events), [
        MatchPhase.resolving,
        MatchPhase.playing,
      ]);
    });

    test('should_run_the_move_and_end_in_victory_when_the_move_wins', () {
      // Rule: PAT-11, PAT-12.
      // Arrange
      final listener = FakeRecordingListener();
      final engine = _engineIn(const PlayingState(), listener);

      // Act
      final result = const ResolvingState<FakeCell, int, FakeState>()
          .resolvePlay(engine, 10);

      // Assert
      expect(result.accepted, isTrue);
      expect(engine.phase, MatchPhase.victory);
      expect(listener.events.last, isA<MatchWon>());
    });

    test('should_run_the_move_and_end_in_game_over_when_the_move_loses', () {
      // Rule: PAT-11, PAT-12.
      // Arrange
      final listener = FakeRecordingListener();
      final engine = _engineIn(const PlayingState(), listener);

      // Act
      final result = const ResolvingState<FakeCell, int, FakeState>()
          .resolvePlay(engine, -5);

      // Assert
      expect(result.accepted, isTrue);
      expect(engine.phase, MatchPhase.gameOver);
      expect(engine.state.counter, -5);
    });

    test('should_go_back_to_playing_and_refuse_when_the_rules_reject', () {
      // Rule: PAT-12.
      // Arrange: the rules check the move once, inside resolving.
      final listener = FakeRecordingListener();
      final engine = _engineIn(const PlayingState(), listener);

      // Act
      final result = engine.dispatch(const PlayMove(0));

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'zero is not a move');
      expect(engine.phase, MatchPhase.playing);
      expect(engine.state.counter, 0);
      expect(listener.names, [
        'MatchStateChanged',
        'MatchStateChanged',
        'MoveRejected',
      ]);
      expect(_phases(listener.events), [
        MatchPhase.resolving,
        MatchPhase.playing,
      ]);
      expect(_reasons(listener.events), ['zero is not a move']);
    });

    test('should_restore_the_move_and_announce_when_undo_is_resolved', () {
      // Rule: APP-08, PAT-11.
      // Arrange
      final listener = FakeRecordingListener();
      final engine = _engineIn(
        const PlayingState(),
        listener,
        history: CommandHistory(),
      );
      engine.dispatch(PlayMove(3));
      listener.events.clear();

      // Act
      const ResolvingState<FakeCell, int, FakeState>().resolveUndo(engine);

      // Assert
      expect(engine.state.counter, 0);
      expect(engine.phase, MatchPhase.playing);
      expect(listener.events.whereType<StateRestored>().single.wasUndo, isTrue);
    });

    test('should_restore_the_move_and_announce_when_redo_is_resolved', () {
      // Rule: APP-08, PAT-11.
      // Arrange
      final listener = FakeRecordingListener();
      final engine = _engineIn(
        const PlayingState(),
        listener,
        history: CommandHistory(),
      );
      engine
        ..dispatch(PlayMove(3))
        ..dispatch(const UndoMove());
      listener.events.clear();

      // Act
      const ResolvingState<FakeCell, int, FakeState>().resolveRedo(engine);

      // Assert
      expect(engine.state.counter, 3);
      expect(engine.phase, MatchPhase.playing);
      expect(
        listener.events.whereType<StateRestored>().single.wasUndo,
        isFalse,
      );
    });

    test('should_end_in_victory_and_announce_the_win_when_a_redo_wins', () {
      // Rule: PAT-12.
      // Arrange: the fake history changes nothing; the state is already won.
      final ctx = FakeMatchContext(
        state: FakeState(counter: 10),
        history: FakeCommandHistory(canRedo: true),
      );

      // Act
      const ResolvingState<FakeCell, int, FakeState>().resolveRedo(ctx);

      // Assert
      expect(ctx.current, isA<VictoryState<FakeCell, int, FakeState>>());
      expect(ctx.events.last, isA<MatchWon>());
    });

    test(
      'should_go_back_to_playing_and_refuse_when_there_is_nothing_to_undo',
      () {
        // Rule: APP-08, PAT-12.
        // Arrange: a history whose undo() answers false.
        final ctx = FakeMatchContext(history: FakeCommandHistory());

        // Act
        final result = const ResolvingState<FakeCell, int, FakeState>()
            .resolveUndo(ctx);

        // Assert
        expect(result.accepted, isFalse);
        expect(result.reason, 'no move to undo');
        expect(ctx.current, isA<PlayingState<FakeCell, int, FakeState>>());
        expect(ctx.events.whereType<StateRestored>(), isEmpty);
        expect(
          [for (final event in ctx.events) event.name],
          ['MatchStateChanged', 'MatchStateChanged', 'MoveRejected'],
        );
        expect(_phases(ctx.events), [MatchPhase.resolving, MatchPhase.playing]);
      },
    );

    test(
      'should_go_back_to_playing_and_refuse_when_there_is_nothing_to_redo',
      () {
        // Rule: APP-08, PAT-12.
        // Arrange: a history whose redo() answers false.
        final ctx = FakeMatchContext(history: FakeCommandHistory());

        // Act
        final result = const ResolvingState<FakeCell, int, FakeState>()
            .resolveRedo(ctx);

        // Assert
        expect(result.accepted, isFalse);
        expect(result.reason, 'no move to redo');
        expect(ctx.current, isA<PlayingState<FakeCell, int, FakeState>>());
        expect(ctx.events.whereType<StateRestored>(), isEmpty);
        expect(
          [for (final event in ctx.events) event.name],
          ['MatchStateChanged', 'MatchStateChanged', 'MoveRejected'],
        );
        expect(_phases(ctx.events), [MatchPhase.resolving, MatchPhase.playing]);
      },
    );

    test('should_not_record_the_move_when_the_rules_reject', () {
      // Rule: PAT-11.
      // Arrange: a real engine is the context, so the move can be saved.
      final history = FakeCommandHistory();
      final engine = _engineIn(
        const PlayingState(),
        FakeRecordingListener(),
        history: history,
      );

      // Act
      final result = const ResolvingState<FakeCell, int, FakeState>()
          .resolvePlay(engine, 0);

      // Assert
      expect(result.accepted, isFalse);
      expect(history.calls, isEmpty);
    });

    test('should_record_the_move_once_when_the_rules_accept', () {
      // Rule: PAT-11.
      // Arrange: a real engine is the context, so the move can be saved.
      final history = FakeCommandHistory();
      final engine = _engineIn(
        const PlayingState(),
        FakeRecordingListener(),
        history: history,
      );

      // Act
      final result = const ResolvingState<FakeCell, int, FakeState>()
          .resolvePlay(engine, 1);

      // Assert
      expect(result.accepted, isTrue);
      expect(history.calls, ['record']);
    });

    test(
      'should_go_back_to_playing_and_rethrow_when_the_rules_throw_on_undo',
      () {
        // Rule: PAT-12.
        // Arrange: the history can undo; the rules' evaluate throws.
        final ctx = FakeMatchContext(
          rules: const _FakeThrowingRules(),
          history: FakeCommandHistory(canUndo: true),
        );

        // Act
        void undo() =>
            const ResolvingState<FakeCell, int, FakeState>().resolveUndo(ctx);

        // Assert
        expect(undo, throwsStateError);
        expect(ctx.current, isA<PlayingState<FakeCell, int, FakeState>>());
        expect(_phases(ctx.events), [MatchPhase.resolving, MatchPhase.playing]);
      },
    );

    test(
      'should_go_back_to_playing_and_rethrow_when_the_rules_throw_on_redo',
      () {
        // Rule: PAT-12.
        // Arrange: the history can redo; the rules' evaluate throws.
        final ctx = FakeMatchContext(
          rules: const _FakeThrowingRules(),
          history: FakeCommandHistory(canRedo: true),
        );

        // Act
        void redo() =>
            const ResolvingState<FakeCell, int, FakeState>().resolveRedo(ctx);

        // Assert
        expect(redo, throwsStateError);
        expect(ctx.current, isA<PlayingState<FakeCell, int, FakeState>>());
        expect(_phases(ctx.events), [MatchPhase.resolving, MatchPhase.playing]);
      },
    );

    test('should_go_back_to_playing_and_rethrow_when_the_rules_throw', () {
      // Rule: PAT-12.
      // Arrange
      final listener = FakeRecordingListener();
      final engine = GameEngine<FakeCell, int, FakeState>(
        const _FakeThrowingRules(),
        FakeState(),
        random: SeededRandom(1),
        moveCounter: MoveCounter(),
        timer: MatchTimer(FakeClock()),
        history: const NoHistory(),
        listenerErrors: FakeListenerErrorSink.expectingNone(),
        initial: const PlayingState(),
      )..subscribe(listener);

      // Act
      void play() => engine.dispatch(const PlayMove(1));

      // Assert
      expect(play, throwsStateError);
      expect(engine.phase, MatchPhase.playing);
      expect(_phases(listener.events), [
        MatchPhase.resolving,
        MatchPhase.playing,
      ]);
    });
  });

  // The state × action table (docs: README, "State"). An entered phase means
  // the action is accepted and the match enters that phase first; "refused"
  // means a rejected result, one `MoveRejected` and no phase change. Playing
  // takes an undo or a redo to resolving only when the history can do it
  // (it can here; the PlayingState group covers the refusals).
  group('State × action table', () {
    const refused = 'refused';
    final states = <_State>[
      const MenuState(),
      const PlayingState(),
      const PausedState(),
      const ResolvingState(),
      const VictoryState(),
      const GameOverState(),
    ];
    const actions = <IMatchAction<int>>[
      StartMatch(),
      PlayMove(1),
      UndoMove(),
      RedoMove(),
      PauseMatch(),
      ResumeMatch(),
    ];
    const table = <MatchPhase, Map<String, String>>{
      MatchPhase.menu: {
        'StartMatch': 'playing',
        'PlayMove': refused,
        'UndoMove': refused,
        'RedoMove': refused,
        'PauseMatch': refused,
        'ResumeMatch': refused,
      },
      MatchPhase.playing: {
        'StartMatch': refused,
        'PlayMove': 'resolving',
        'UndoMove': 'resolving',
        'RedoMove': 'resolving',
        'PauseMatch': 'paused',
        'ResumeMatch': refused,
      },
      MatchPhase.paused: {
        'StartMatch': refused,
        'PlayMove': refused,
        'UndoMove': refused,
        'RedoMove': refused,
        'PauseMatch': refused,
        'ResumeMatch': 'playing',
      },
      MatchPhase.resolving: {
        'StartMatch': refused,
        'PlayMove': refused,
        'UndoMove': refused,
        'RedoMove': refused,
        'PauseMatch': refused,
        'ResumeMatch': refused,
      },
      MatchPhase.victory: {
        'StartMatch': refused,
        'PlayMove': refused,
        'UndoMove': refused,
        'RedoMove': refused,
        'PauseMatch': refused,
        'ResumeMatch': refused,
      },
      MatchPhase.gameOver: {
        'StartMatch': refused,
        'PlayMove': refused,
        'UndoMove': refused,
        'RedoMove': refused,
        'PauseMatch': refused,
        'ResumeMatch': refused,
      },
    };

    test('should_cover_every_phase_and_action_when_the_table_is_read', () {
      // Rule: PAT-12.
      // Arrange
      final statePhases = [for (final state in states) state.phase];
      final actionNames = [for (final action in actions) '$action'];

      // Act
      final rows = table.keys.toList();

      // Assert: a phase or an action the table doesn't know fails here.
      expect(statePhases, unorderedEquals(MatchPhase.values));
      expect(rows, unorderedEquals(MatchPhase.values));
      for (final row in table.values) {
        expect(row.keys, unorderedEquals(actionNames));
      }
    });

    for (final state in states) {
      for (final action in actions) {
        final expected = table[state.phase]?['$action'] ?? 'unknown';
        test('should_be_${expected}_when_${_snake(state.phase.name)}_gets_'
            '${_snake('$action')}', () {
          // Rule: PAT-12.
          // Arrange: a real engine as the context, with a move to undo and
          // a taken-back move to redo.
          final listener = FakeRecordingListener();
          final history = CommandHistory();
          final engine = _engineIn(state, listener, history: history);
          history
            ..record(
              MoveCommand<FakeCell, int, FakeState>(engine, 1)..execute(),
            )
            ..record(
              MoveCommand<FakeCell, int, FakeState>(engine, 1)..execute(),
            )
            ..undo();

          // Act
          final result = engine.dispatch(action);

          // Assert
          final entered = _phases(listener.events);
          if (expected == refused) {
            expect(result.accepted, isFalse);
            expect(entered, isEmpty);
            expect(_reasons(listener.events), hasLength(1));
            expect(engine.phase, state.phase);
          } else {
            expect(result.accepted, isTrue);
            expect(entered.first.name, expected);
          }
        });
      }
    }
  });

  group('Engine transitions', () {
    test('should_announce_the_new_phase_before_the_turn_when_won', () {
      // Rule: PAT-10, PAT-12.
      // Arrange
      final listener = FakeRecordingListener();
      final engine = _engineIn(const PlayingState(), listener);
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

    test('should_start_the_clock_when_the_match_goes_from_menu_to_playing', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final clock = FakeClock();
      final engine = _engineTimedBy(MatchTimer(clock));

      // Act
      engine.dispatch(const StartMatch());
      clock.time = const Duration(seconds: 7);

      // Assert
      expect(engine.elapsed, const Duration(seconds: 7));
    });

    test('should_never_pause_the_clock_when_a_move_goes_through_resolving', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final timer = FakeMatchTimer();
      final engine = _engineTimedBy(timer)..dispatch(const StartMatch());

      // Act: Playing -> Resolving -> Playing.
      engine.dispatch(const PlayMove(1));

      // Assert
      expect(engine.phase, MatchPhase.playing);
      expect(timer.calls, isNot(contains('pause')));
    });

    test('should_count_on_from_the_paused_total_when_the_match_resumes', () {
      // Rule: FIT-11, PAT-12.
      // Arrange: 3 s playing, then paused until 10 s.
      final clock = FakeClock();
      final engine = _engineTimedBy(MatchTimer(clock))
        ..dispatch(const StartMatch());
      clock.time = const Duration(seconds: 3);
      engine.dispatch(const PauseMatch());
      clock.time = const Duration(seconds: 10);

      // Act: resume, then 4 s more of playing.
      engine.dispatch(const ResumeMatch());
      clock.time = const Duration(seconds: 14);

      // Assert: only the playing time, 3 + 4.
      expect(engine.elapsed, const Duration(seconds: 7));
    });

    test(
      'should_keep_the_clock_growing_when_a_move_goes_through_resolving',
      () {
        // Rule: FIT-11, PAT-12.
        // Arrange
        final clock = FakeClock();
        final engine = _engineTimedBy(MatchTimer(clock))
          ..dispatch(const StartMatch());
        clock.time = const Duration(seconds: 5);

        // Act: Playing -> Resolving -> Playing, then 3 s more.
        engine.dispatch(const PlayMove(1));
        final afterMove = engine.elapsed;
        clock.time = const Duration(seconds: 8);

        // Assert: no reset and no pause across the move.
        expect(afterMove, const Duration(seconds: 5));
        expect(engine.elapsed, const Duration(seconds: 8));
      },
    );

    test('should_stop_the_clock_when_the_match_is_paused', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final clock = FakeClock();
      final engine = _engineTimedBy(MatchTimer(clock))
        ..dispatch(const StartMatch());
      clock.time = const Duration(seconds: 2);

      // Act
      engine.dispatch(const PauseMatch());
      clock.time = const Duration(seconds: 50);

      // Assert
      expect(engine.elapsed, const Duration(seconds: 2));
    });

    test('should_stop_the_clock_when_the_match_is_won', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final clock = FakeClock();
      final engine = _engineTimedBy(MatchTimer(clock))
        ..dispatch(const StartMatch());
      clock.time = const Duration(seconds: 3);

      // Act
      engine.dispatch(const PlayMove(10));
      clock.time = const Duration(seconds: 40);

      // Assert
      expect(engine.phase, MatchPhase.victory);
      expect(engine.elapsed, const Duration(seconds: 3));
    });

    test('should_stop_the_clock_when_the_match_is_lost', () {
      // Rule: FIT-11, PAT-12.
      // Arrange
      final clock = FakeClock();
      final engine = _engineTimedBy(MatchTimer(clock))
        ..dispatch(const StartMatch());
      clock.time = const Duration(seconds: 4);

      // Act
      engine.dispatch(const PlayMove(-5));
      clock.time = const Duration(seconds: 40);

      // Assert
      expect(engine.phase, MatchPhase.gameOver);
      expect(engine.elapsed, const Duration(seconds: 4));
    });

    test('should_run_the_clock_only_in_playing_and_resolving', () {
      // Rule: PAT-12.
      // Arrange
      final states = <_State>[
        const MenuState(),
        const PlayingState(),
        const PausedState(),
        const ResolvingState(),
        const VictoryState(),
        const GameOverState(),
      ];

      // Act
      final running = [
        for (final state in states)
          if (state.clockRuns) state.phase,
      ];

      // Assert
      expect(running, [MatchPhase.playing, MatchPhase.resolving]);
    });

    test('should_refuse_without_events_when_asked_while_announcing', () {
      // Rule: PAT-10.
      // Arrange
      final listener = FakeRecordingListener();
      final engine = _engineIn(const PlayingState(), listener);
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

/// Rules that fail on every move and every evaluation, to drive the match
/// through a crash.
final class _FakeThrowingRules implements IGameRules<FakeCell, int, FakeState> {
  const _FakeThrowingRules();

  @override
  Validation validate(FakeState state, int move) => const Validation.accepted();

  @override
  TurnResult<FakeState> takeTurn(FakeState state, int move) =>
      throw StateError('the rules failed');

  @override
  Outcome evaluate(FakeState state) => throw StateError('the rules failed');
}
