import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/continuable_won.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/match_resumed.dart';
import 'package:domain/engine/events/match_started.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_outcome.dart';
import 'package:domain/engine/states/continuable_victory_state.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/states/paused_state.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/engine/states/resolving_state.dart';
import 'package:domain/engine/states/victory_state.dart';
import 'package:domain/engine/turn_result.dart';
import 'package:domain/engine/game_result.dart';
import 'package:test/test.dart';

import 'fake_game.dart';
import 'fakes.dart';

typedef _State = IMatchState<FakeCell, int, FakeState>;

/// A session without undo whose match starts in [state], heard by
/// [listener].
GameSession<FakeCell, int, FakeState, IDomainEvent> _sessionIn(
  _State state,
  FakeRecordingListener listener,
) => fakeSession(matchState: state)
  ..subscribeTurns(listener)
  ..subscribeMatch(listener.match);

/// The reasons of the `MoveRejected` events in [events].
List<String> _reasons(List<IDomainEvent> events) => [
  for (final event in events.whereType<MoveRejected>()) event.reason,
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
      final result = const MenuState<FakeCell, int, FakeState>().start(ctx);

      // Assert
      expect(result.accepted, isTrue);
      expect(result.reason, 'accepted');
      expect(ctx.current, isA<PlayingState<FakeCell, int, FakeState>>());
      expect(ctx.entered, [MatchPhase.playing]);
      expect(ctx.events, anyElement(isA<MatchStarted>()));
    });
  });

  group('PlayingState', () {
    test('should_refuse_undo_and_redo_when_there_is_nothing_to_take_back', () {
      // Rule: APP-08, PAT-12.
      // Arrange
      final history = FakeCommandHistory();
      final ctx = FakeMatchContext();
      const playing = PlayingState<FakeCell, int, FakeState>();

      // Act
      final results = [playing.undo(ctx, history), playing.redo(ctx, history)];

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
      final ctx = FakeMatchContext();
      const playing = PlayingState<FakeCell, int, FakeState>();

      // Act
      final results = [playing.undo(ctx, history), playing.redo(ctx, history)];

      // Assert: each one passes through resolving and lands in playing.
      expect([for (final r in results) r.accepted], [true, true]);
      expect(history.calls, ['undo', 'redo']);
      expect(ctx.entered, [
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
      final result = const PlayingState<FakeCell, int, FakeState>().pause(ctx);

      // Assert
      expect(result.accepted, isTrue);
      expect(ctx.current, isA<PausedState<FakeCell, int, FakeState>>());
      expect(ctx.entered, [MatchPhase.paused]);
    });
  });

  group('PausedState', () {
    test('should_move_to_playing_and_announce_when_resumed', () {
      // Rule: PAT-12.
      // Arrange
      final ctx = FakeMatchContext();

      // Act
      final result = const PausedState<FakeCell, int, FakeState>().resume(ctx);

      // Assert
      expect(result.accepted, isTrue);
      expect(ctx.current, isA<PlayingState<FakeCell, int, FakeState>>());
      expect(ctx.entered, [MatchPhase.playing]);
    });
  });

  group('ContinuableVictoryState', () {
    test(
      'should_go_back_to_playing_and_announce_when_the_player_keeps_playing',
      () {
        // Rule: MRG-08.
        // Arrange
        final ctx = FakeMatchContext();

        // Act
        final result = const ContinuableVictoryState<FakeCell, int, FakeState>()
            .resume(ctx);

        // Assert
        expect(result.accepted, isTrue);
        expect(ctx.entered, [MatchPhase.playing]);
        expect(ctx.events, [isA<MatchResumed>()]);
      },
    );

    test('should_refuse_every_other_request_when_the_match_is_won', () {
      // Rule: MRG-08, MRG-10.
      // Arrange
      const state = ContinuableVictoryState<FakeCell, int, FakeState>();
      final ctx = FakeMatchContext();
      final history = FakeCommandHistory(canUndo: true, canRedo: true);

      // Act
      final results = [
        state.start(ctx),
        state.pause(ctx),
        state.play(ctx, 1),
        state.undo(ctx, history),
        state.redo(ctx, history),
      ];

      // Assert
      expect([for (final r in results) r.accepted], everyElement(isFalse));
      expect(ctx.entered, isEmpty);
      expect(history.calls, isEmpty);
    });

    test('should_stop_the_clock_and_be_a_victory_when_it_is_current', () {
      // Rule: MRG-08.
      // Arrange
      const state = ContinuableVictoryState<FakeCell, int, FakeState>();

      // Act
      final shown = [state.phase, state.clockRuns];

      // Assert
      expect(shown, [MatchPhase.victory, false]);
    });
  });

  group('ContinuableWon', () {
    test(
      'should_end_in_a_victory_the_player_can_go_on_from_and_announce_the_win_when_it_leaves',
      () {
        // Rule: MRG-08.
        // Arrange
        final ctx = FakeMatchContext(state: FakeState(counter: 10));

        // Act
        final result = const ContinuableWon().leave(ctx, const []);

        // Assert
        expect(result.accepted, isTrue);
        expect(
          ctx.current,
          isA<ContinuableVictoryState<FakeCell, int, FakeState>>(),
        );
        expect(ctx.events.whereType<MatchWon>(), hasLength(1));
      },
    );
  });

  group('ResolvingState', () {
    test('should_run_the_move_and_stay_in_play_when_the_match_goes_on', () {
      // Rule: PAT-11, PAT-12.
      // Arrange: a real session is the context, so the move can be saved.
      final listener = FakeRecordingListener();
      final session = _sessionIn(const PlayingState(), listener);
      final heardIn = <MatchPhase>[];
      listener.onEachEvent = (_) => heardIn.add(session.phase);

      // Act
      final result = const ResolvingState<FakeCell, int, FakeState>()
          .resolvePlay(session, 1);

      // Assert
      expect(result.accepted, isTrue);
      expect(session.phase, MatchPhase.playing);
      expect(session.state.counter, 1);
      expect(heardIn, [MatchPhase.resolving]);
    });

    test('should_run_the_move_and_end_in_victory_when_the_move_wins', () {
      // Rule: PAT-11, PAT-12.
      // Arrange
      final listener = FakeRecordingListener();
      final session = _sessionIn(const PlayingState(), listener);
      final heardIn = <MatchPhase>[];
      listener.onEachEvent = (_) => heardIn.add(session.phase);

      // Act
      final result = const ResolvingState<FakeCell, int, FakeState>()
          .resolvePlay(session, 10);

      // Assert
      expect(result.accepted, isTrue);
      expect(session.phase, MatchPhase.victory);
      expect(listener.events, anyElement(isA<MatchWon>()));
    });

    test('should_run_the_move_and_end_in_game_over_when_the_move_loses', () {
      // Rule: PAT-11, PAT-12.
      // Arrange
      final listener = FakeRecordingListener();
      final session = _sessionIn(const PlayingState(), listener);
      final heardIn = <MatchPhase>[];
      listener.onEachEvent = (_) => heardIn.add(session.phase);

      // Act
      final result = const ResolvingState<FakeCell, int, FakeState>()
          .resolvePlay(session, -5);

      // Assert
      expect(result.accepted, isTrue);
      expect(session.phase, MatchPhase.gameOver);
      expect(session.state.counter, -5);
    });

    test('should_stay_in_playing_and_refuse_when_the_rules_reject', () {
      // Rule: PAT-12.
      // Arrange: Playing validates the move before handing it over.
      final listener = FakeRecordingListener();
      final session = _sessionIn(const PlayingState(), listener);
      final heardIn = <MatchPhase>[];
      listener.onEachEvent = (_) => heardIn.add(session.phase);

      // Act
      final result = session.play(0);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'zero is not a move');
      expect(session.phase, MatchPhase.playing);
      expect(session.state.counter, 0);
      expect(listener.names, ['MoveRejected']);
      expect(_reasons(listener.events), ['zero is not a move']);
    });

    test('should_restore_the_move_and_announce_when_undo_is_resolved', () {
      // Rule: APP-08, PAT-11.
      // Arrange
      final listener = FakeRecordingListener();
      final history =
          CommandHistory<MoveCommand<FakeCell, int, FakeState, IDomainEvent>>();
      final session =
          fakeUndoableSession(
              matchState: const PlayingState(),
              history: history,
            )
            ..subscribeTurns(listener)
            ..subscribeMatch(listener.match);
      session.play(3);
      listener.events.clear();

      // Act
      const ResolvingState<FakeCell, int, FakeState>().resolveUndo(
        session,
        history,
      );

      // Assert
      expect(session.state.counter, 0);
      expect(session.phase, MatchPhase.playing);
      expect(listener.events.whereType<StateRestored>().single.wasUndo, isTrue);
    });

    test('should_restore_the_move_and_announce_when_redo_is_resolved', () {
      // Rule: APP-08, PAT-11.
      // Arrange
      final listener = FakeRecordingListener();
      final history =
          CommandHistory<MoveCommand<FakeCell, int, FakeState, IDomainEvent>>();
      final session =
          fakeUndoableSession(
              matchState: const PlayingState(),
              history: history,
            )
            ..subscribeTurns(listener)
            ..subscribeMatch(listener.match);
      session
        ..play(3)
        ..undo();
      listener.events.clear();

      // Act
      const ResolvingState<FakeCell, int, FakeState>().resolveRedo(
        session,
        history,
      );

      // Assert
      expect(session.state.counter, 3);
      expect(session.phase, MatchPhase.playing);
      expect(
        listener.events.whereType<StateRestored>().single.wasUndo,
        isFalse,
      );
    });

    test('should_end_in_victory_and_announce_the_win_when_a_redo_wins', () {
      // Rule: PAT-12.
      // Arrange: the fake history changes nothing; the state is already won.
      final ctx = FakeMatchContext(state: FakeState(counter: 10));

      // Act
      const ResolvingState<FakeCell, int, FakeState>().resolveRedo(
        ctx,
        FakeCommandHistory(canRedo: true),
      );

      // Assert
      expect(ctx.current, isA<VictoryState<FakeCell, int, FakeState>>());
      expect(ctx.events, anyElement(isA<MatchWon>()));
    });

    test(
      'should_go_back_to_playing_and_rethrow_when_the_rules_throw_on_undo',
      () {
        // Rule: PAT-12.
        // Arrange: the history can undo; the rules' evaluate throws.
        final ctx = FakeMatchContext(rules: const _FakeThrowingRules());

        // Act
        void undo() => const ResolvingState<FakeCell, int, FakeState>()
            .resolveUndo(ctx, FakeCommandHistory(canUndo: true));

        // Assert
        expect(undo, throwsStateError);
        expect(ctx.current, isA<PlayingState<FakeCell, int, FakeState>>());
        expect(ctx.entered, [MatchPhase.resolving, MatchPhase.playing]);
      },
    );

    test(
      'should_go_back_to_playing_and_rethrow_when_the_rules_throw_on_redo',
      () {
        // Rule: PAT-12.
        // Arrange: the history can redo; the rules' evaluate throws.
        final ctx = FakeMatchContext(rules: const _FakeThrowingRules());

        // Act
        void redo() => const ResolvingState<FakeCell, int, FakeState>()
            .resolveRedo(ctx, FakeCommandHistory(canRedo: true));

        // Assert
        expect(redo, throwsStateError);
        expect(ctx.current, isA<PlayingState<FakeCell, int, FakeState>>());
        expect(ctx.entered, [MatchPhase.resolving, MatchPhase.playing]);
      },
    );

    test('should_go_back_to_playing_and_rethrow_when_the_rules_throw', () {
      // Rule: PAT-12.
      // Arrange
      final listener = FakeRecordingListener();
      final session =
          fakeSession(
              rules: const _FakeThrowingRules(),
              matchState: const PlayingState(),
            )
            ..subscribeTurns(listener)
            ..subscribeMatch(listener.match);

      // Act
      void play() => session.play(1);

      // Assert
      expect(play, throwsStateError);
      expect(session.phase, MatchPhase.playing);
      expect(listener.events, isEmpty);
    });
  });

  // The state × action table (docs: README, "State"). A phase means the
  // action is accepted and leaves the match in that phase (a play, an undo
  // or a redo passes through resolving and, with the fake rules, goes back
  // to playing); "refused" means a rejected result, one `MoveRejected` and
  // no phase change. Playing takes an undo or a redo only when the history
  // can do it (it can here; the PlayingState group covers the refusals).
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
    // Each request the undoable session accepts, by name.
    final requests =
        <
          String,
          ActionResult Function(
            UndoableGameSession<FakeCell, int, FakeState, IDomainEvent>,
          )
        >{
          'start': (session) => session.start(),
          'play': (session) => session.play(1),
          'undo': (session) => session.undo(),
          'redo': (session) => session.redo(),
          'pause': (session) => session.pause(),
          'resume': (session) => session.resume(),
        };
    const table = <MatchPhase, Map<String, String>>{
      MatchPhase.menu: {
        'start': 'playing',
        'play': refused,
        'undo': refused,
        'redo': refused,
        'pause': refused,
        'resume': refused,
      },
      MatchPhase.playing: {
        'start': refused,
        'play': 'playing',
        'undo': 'playing',
        'redo': 'playing',
        'pause': 'paused',
        'resume': refused,
      },
      MatchPhase.paused: {
        'start': refused,
        'play': refused,
        'undo': refused,
        'redo': refused,
        'pause': refused,
        'resume': 'playing',
      },
      MatchPhase.resolving: {
        'start': refused,
        'play': refused,
        'undo': refused,
        'redo': refused,
        'pause': refused,
        'resume': refused,
      },
      MatchPhase.victory: {
        'start': refused,
        'play': refused,
        'undo': refused,
        'redo': refused,
        'pause': refused,
        'resume': refused,
      },
      MatchPhase.gameOver: {
        'start': refused,
        'play': refused,
        'undo': refused,
        'redo': refused,
        'pause': refused,
        'resume': refused,
      },
    };

    test('should_cover_every_phase_and_request_when_the_table_is_read', () {
      // Rule: PAT-12.
      // Arrange
      final statePhases = [for (final state in states) state.phase];
      final requestNames = requests.keys.toList();

      // Act
      final rows = table.keys.toList();

      // Assert: a phase or a request the table doesn't know fails here.
      expect(statePhases, unorderedEquals(MatchPhase.values));
      expect(rows, unorderedEquals(MatchPhase.values));
      for (final row in table.values) {
        expect(row.keys, unorderedEquals(requestNames));
      }
    });

    for (final state in states) {
      for (final request in requests.entries) {
        final expected = table[state.phase]?[request.key] ?? 'unknown';
        test('should_be_${expected}_when_${_snake(state.phase.name)}_gets_'
            '${request.key}', () {
          // Rule: PAT-12.
          // Arrange: a real undoable session as the context, with a move
          // to undo and a taken-back move to redo.
          final listener = FakeRecordingListener();
          final engine = GameEngine<FakeCell, int, FakeState, IDomainEvent>(
            FakeRules(),
            FakeState(),
          );
          final history =
              CommandHistory<
                  MoveCommand<FakeCell, int, FakeState, IDomainEvent>
                >()
                ..record(
                  MoveCommand<FakeCell, int, FakeState, IDomainEvent>(engine, 1)
                    ..execute(),
                )
                ..record(
                  MoveCommand<FakeCell, int, FakeState, IDomainEvent>(engine, 1)
                    ..execute(),
                )
                ..undo();
          final session =
              UndoableGameSession<FakeCell, int, FakeState, IDomainEvent>(
                  engine,
                  state,
                  moveCounter: MoveCounter(),
                  timer: MatchTimer(FakeClock()),
                  history: history,
                )
                ..subscribeTurns(listener)
                ..subscribeMatch(listener.match);

          // Act
          final result = request.value(session);

          // Assert
          if (expected == refused) {
            expect(result.accepted, isFalse);
            expect(_reasons(listener.events), hasLength(1));
            expect(session.phase, state.phase);
          } else {
            expect(result.accepted, isTrue);
            expect(session.phase.name, expected);
          }
        });
      }
    }
  });

  group('IMatchState', () {
    test('should_run_the_clock_when_the_phase_is_playing_or_resolving', () {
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
  });
}

/// Rules that fail on every move and every evaluation, to drive the match
/// through a crash.
final class _FakeThrowingRules
    implements IGameRules<FakeCell, int, FakeState, IDomainEvent> {
  const _FakeThrowingRules();

  @override
  ActionResult validate(FakeState state, int move) =>
      const ActionResult.accepted();

  @override
  TurnResult<FakeState, IDomainEvent> takeTurn(FakeState state, int move) =>
      throw StateError('the rules failed');

  @override
  IOutcome evaluate(FakeState state) => throw StateError('the rules failed');

  @override
  GameResult conclude(FakeState state, Duration elapsed, {required bool won}) =>
      throw StateError('the rules failed');
}
