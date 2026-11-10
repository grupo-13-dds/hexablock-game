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
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/i_match_action.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/states/pause_match.dart';
import 'package:domain/engine/states/paused_state.dart';
import 'package:domain/engine/states/play_move.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/engine/states/redo_move.dart';
import 'package:domain/engine/states/resolving_state.dart';
import 'package:domain/engine/states/resume_match.dart';
import 'package:domain/engine/states/start_match.dart';
import 'package:domain/engine/states/undo_move.dart';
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
  initial: state,
)..subscribe(listener);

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
        ['there is nothing to undo', 'there is nothing to redo'],
      );
      expect(_reasons(ctx.events), [
        'there is nothing to undo',
        'there is nothing to redo',
      ]);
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
            ..run(MoveCommand<FakeCell, int, FakeState>(engine, 1))
            ..run(MoveCommand<FakeCell, int, FakeState>(engine, 1))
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

    test(
      'should_drive_the_clock_from_the_phase_entered_when_the_match_moves',
      () {
        // Rule: FIT-11, PAT-12.
        // Arrange
        final timer = FakeMatchTimer();
        final engine = GameEngine<FakeCell, int, FakeState>(
          FakeRules(),
          FakeState(),
          random: SeededRandom(1),
          moveCounter: MoveCounter(),
          timer: timer,
          history: const NoHistory(),
        );

        // Act: start, pause, resume, then a winning move.
        engine
          ..dispatch(const StartMatch())
          ..dispatch(const PauseMatch())
          ..dispatch(const ResumeMatch())
          ..dispatch(const PlayMove(10));

        // Assert: resolving leaves the clock alone; victory stops it.
        expect(timer.calls, ['start', 'pause', 'resume', 'pause']);
        expect(engine.phase, MatchPhase.victory);
      },
    );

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

/// Rules that fail on every move, to drive the engine through a crash.
final class _FakeThrowingRules implements IGameRules<FakeCell, int, FakeState> {
  const _FakeThrowingRules();

  @override
  Validation validate(FakeState state, int move) => const Validation.accepted();

  @override
  TurnResult<FakeState> takeTurn(FakeState state, int move) =>
      throw StateError('the rules failed');

  @override
  Outcome evaluate(FakeState state) => Outcome.playing;
}
