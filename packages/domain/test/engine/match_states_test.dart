import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/match_state_changed.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/i_state_transition.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/states/paused_state.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/engine/states/resolving_state.dart';
import 'package:domain/engine/states/victory_state.dart';
import 'package:domain/engine/turn_result.dart';
import 'package:domain/engine/validation.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

typedef _State = IMatchState<FakeCell, int, FakeState>;

/// An engine whose match starts in [state], with a listener attached.
(GameEngine<FakeCell, int, FakeState>, FakeRecordingListener) _engineIn(
  _State state, {
  CommandHistory<MoveCommand<FakeCell, int, FakeState>>? history,
}) {
  final engine = GameEngine<FakeCell, int, FakeState>(
    FakeRules(),
    FakeState(),
    initial: state,
    history: history,
  );
  final listener = FakeRecordingListener();
  engine.subscribe(listener);
  return (engine, listener);
}

/// Sends every request the match can receive, in order.
void _requestEverything(GameEngine<FakeCell, int, FakeState> engine) {
  engine
    ..start()
    ..play(1)
    ..pause()
    ..resume()
    ..undo()
    ..redo();
}

List<String> _reasons(FakeRecordingListener listener) => [
  for (final event in listener.events.whereType<MoveRejected>()) event.reason,
];

void main() {
  group('MenuState', () {
    test('should_start_playing_when_started', () {
      // Arrange
      final (engine, listener) = _engineIn(
        MenuState<FakeCell, int, FakeState>(),
      );

      // Act
      engine.start();

      // Assert
      expect(engine.matchState, isA<PlayingState<FakeCell, int, FakeState>>());
      expect(listener.names, ['MatchStateChanged', 'MatchStarted']);
    });

    test('should_refuse_everything_else_when_not_started', () {
      // Arrange
      final (engine, listener) = _engineIn(
        MenuState<FakeCell, int, FakeState>(),
      );

      // Act
      engine
        ..play(1)
        ..pause()
        ..resume()
        ..undo()
        ..redo();

      // Assert
      expect(_reasons(listener), List.filled(5, 'the match has not started'));
      expect(engine.matchState.name, 'menu');
    });
  });

  group('PlayingState', () {
    test('should_pass_through_resolving_when_a_move_is_played', () {
      // Arrange
      final (engine, listener) = _engineIn(
        PlayingState<FakeCell, int, FakeState>(),
      );

      // Act
      engine.play(1);

      // Assert
      final phases = [
        for (final event in listener.events.whereType<MatchStateChanged>())
          event.state,
      ];
      expect(phases, ['resolving', 'playing']);
      expect(engine.state.counter, 1);
    });

    test('should_pause_when_paused', () {
      // Arrange
      final (engine, _) = _engineIn(PlayingState<FakeCell, int, FakeState>());

      // Act
      engine.pause();

      // Assert
      expect(engine.matchState, isA<PausedState<FakeCell, int, FakeState>>());
    });

    test('should_refuse_start_and_resume_when_already_running', () {
      // Arrange
      final (engine, listener) = _engineIn(
        PlayingState<FakeCell, int, FakeState>(),
      );

      // Act
      engine
        ..start()
        ..resume();

      // Assert
      expect(
        _reasons(listener),
        List.filled(2, 'the match is already running'),
      );
      expect(listener.names, isNot(contains('MatchStateChanged')));
    });

    test('should_keep_playing_without_a_change_when_a_move_is_undone', () {
      // Arrange
      final (engine, listener) = _engineIn(
        PlayingState<FakeCell, int, FakeState>(),
        history: CommandHistory(),
      );
      engine.play(2);
      listener.events.clear();

      // Act
      final undone = engine.undo();

      // Assert
      expect(undone, isTrue);
      expect(listener.names, ['StateRestored']);
      expect(engine.matchState.name, 'playing');
    });

    test('should_refuse_undo_and_redo_when_there_is_no_history', () {
      // Arrange
      final (engine, listener) = _engineIn(
        PlayingState<FakeCell, int, FakeState>(),
      );

      // Act
      engine
        ..undo()
        ..redo();

      // Assert
      expect(_reasons(listener), [
        'there is nothing to undo',
        'there is nothing to redo',
      ]);
    });
  });

  group('ResolvingState', () {
    test('should_refuse_every_request_when_a_turn_is_being_resolved', () {
      // Arrange
      final (engine, listener) = _engineIn(
        ResolvingState<FakeCell, int, FakeState>(),
        history: CommandHistory(),
      );

      // Act
      _requestEverything(engine);

      // Assert
      expect(_reasons(listener), List.filled(6, 'a turn is being resolved'));
      expect(engine.state.counter, 0);
      expect(engine.matchState.name, 'resolving');
    });

    test('should_go_back_to_playing_when_the_rules_throw', () {
      // Arrange
      final engine = GameEngine<FakeCell, int, FakeState>(
        _FakeThrowingRules(),
        FakeState(),
        initial: PlayingState<FakeCell, int, FakeState>(),
      );
      final listener = FakeRecordingListener();
      engine.subscribe(listener);

      // Act
      void play() => engine.play(1);

      // Assert
      expect(play, throwsStateError);
      expect(engine.matchState.name, 'playing');
      expect(listener.names, ['MatchStateChanged', 'MatchStateChanged']);
    });
    test('should_go_back_to_playing_when_there_is_nothing_to_replay', () {
      // Arrange
      final transition = _FakeRecordingTransition();
      final empty = CommandHistory<MoveCommand<FakeCell, int, FakeState>>();

      // Act
      void replay() => ResolvingState<FakeCell, int, FakeState>().replay(
        transition,
        empty,
        null,
      );

      // Assert
      expect(replay, throwsStateError);
      expect(transition.phases, ['playing']);
    });
  });

  group('PausedState', () {
    test('should_play_again_when_resumed', () {
      // Arrange
      final (engine, listener) = _engineIn(
        PausedState<FakeCell, int, FakeState>(),
      );

      // Act
      engine.resume();

      // Assert
      expect(engine.matchState.name, 'playing');
      expect(listener.names, ['MatchStateChanged', 'MatchResumed']);
    });

    test('should_refuse_the_rest_when_paused', () {
      // Arrange
      final (engine, listener) = _engineIn(
        PausedState<FakeCell, int, FakeState>(),
        history: CommandHistory(),
      );

      // Act
      engine
        ..start()
        ..play(1)
        ..pause()
        ..undo()
        ..redo();

      // Assert
      expect(_reasons(listener), List.filled(5, 'the match is paused'));
      expect(engine.matchState.name, 'paused');
    });
  });

  group('VictoryState', () {
    test('should_refuse_everything_when_the_match_is_won', () {
      // Arrange
      final (engine, listener) = _engineIn(
        VictoryState<FakeCell, int, FakeState>(),
        history: CommandHistory(),
      );

      // Act
      _requestEverything(engine);

      // Assert
      expect(_reasons(listener), List.filled(6, 'the match is over'));
      expect(engine.matchState.name, 'victory');
    });
  });

  group('GameOverState', () {
    test('should_play_again_when_the_losing_move_is_undone', () {
      // Arrange
      final (engine, listener) = _engineIn(
        PlayingState<FakeCell, int, FakeState>(),
        history: CommandHistory(),
      );
      engine.play(-5);
      listener.events.clear();

      // Act
      final undone = engine.undo();

      // Assert
      expect(undone, isTrue);
      expect(engine.matchState.name, 'playing');
      expect(listener.names, ['MatchStateChanged', 'StateRestored']);
    });

    test('should_refuse_the_rest_when_the_match_is_lost', () {
      // Arrange
      final (engine, listener) = _engineIn(
        GameOverState<FakeCell, int, FakeState>(),
        history: CommandHistory(),
      );

      // Act
      engine
        ..start()
        ..play(1)
        ..pause()
        ..resume()
        ..redo();

      // Assert
      expect(_reasons(listener), List.filled(5, 'the match is over'));
      expect(engine.matchState.name, 'game over');
    });
  });

  group('Undo availability', () {
    test('should_offer_undo_only_when_the_phase_would_allow_it', () {
      // Arrange: a played move and a taken-back one in every phase.
      final offered = <String, (bool, bool)>{};
      final phases = <_State>[
        MenuState<FakeCell, int, FakeState>(),
        PlayingState<FakeCell, int, FakeState>(),
        ResolvingState<FakeCell, int, FakeState>(),
        PausedState<FakeCell, int, FakeState>(),
        VictoryState<FakeCell, int, FakeState>(),
        GameOverState<FakeCell, int, FakeState>(),
      ];

      // Act
      for (final phase in phases) {
        final history = CommandHistory<MoveCommand<FakeCell, int, FakeState>>();
        final setup =
            GameEngine<FakeCell, int, FakeState>(
                FakeRules(),
                FakeState(),
                initial: PlayingState<FakeCell, int, FakeState>(),
                history: history,
              )
              ..play(1)
              ..play(1)
              ..undo();
        final engine = GameEngine<FakeCell, int, FakeState>(
          FakeRules(),
          setup.state,
          initial: phase,
          history: history,
        );
        offered[phase.name] = (engine.canUndo, engine.canRedo);
      }

      // Assert: (canUndo, canRedo) per phase.
      expect(offered, {
        'menu': (false, false),
        'playing': (true, true),
        'resolving': (false, false),
        'paused': (false, false),
        'victory': (false, false),
        'game over': (true, false),
      });
    });
  });

  group('Undo availability matches the result', () {
    for (final phase in <_State>[
      MenuState<FakeCell, int, FakeState>(),
      PlayingState<FakeCell, int, FakeState>(),
      ResolvingState<FakeCell, int, FakeState>(),
      PausedState<FakeCell, int, FakeState>(),
      VictoryState<FakeCell, int, FakeState>(),
      GameOverState<FakeCell, int, FakeState>(),
    ]) {
      test('should_undo_and_redo_exactly_as_offered_when_${phase.name}', () {
        // Arrange: a played move and a taken-back one, then the phase.
        final history = CommandHistory<MoveCommand<FakeCell, int, FakeState>>();
        final setup =
            GameEngine<FakeCell, int, FakeState>(
                FakeRules(),
                FakeState(),
                initial: PlayingState<FakeCell, int, FakeState>(),
                history: history,
              )
              ..play(1)
              ..play(1)
              ..undo();
        GameEngine<FakeCell, int, FakeState> engineIn() =>
            GameEngine<FakeCell, int, FakeState>(
              FakeRules(),
              setup.state,
              initial: phase,
              history: history,
            );
        final forUndo = engineIn();
        final offeredUndo = forUndo.canUndo;
        final forRedo = engineIn();
        final offeredRedo = forRedo.canRedo;

        // Act
        final undone = forUndo.undo();
        if (undone) history.redo();
        final redone = forRedo.redo();

        // Assert
        expect(undone, offeredUndo);
        expect(redone, offeredRedo);
      });
    }
  });

  group('IStateTransition', () {
    test('should_announce_the_turn_then_the_change_then_the_end_when_won', () {
      // Arrange
      final (engine, listener) = _engineIn(
        PlayingState<FakeCell, int, FakeState>(),
      );
      engine.play(8);
      listener.events.clear();
      final heard = <String>[];
      listener.onEachEvent = (_) => heard.add(engine.matchState.name);

      // Act
      engine.play(2);

      // Assert: the turn's event is heard while resolving, the rest after.
      expect(listener.names, [
        'MatchStateChanged',
        'FakeEvent',
        'PointsScored',
        'MatchStateChanged',
        'MatchWon',
      ]);
      expect(heard, [
        'resolving',
        'resolving',
        'resolving',
        'victory',
        'victory',
      ]);
    });

    test('should_follow_the_phase_a_state_picks_when_the_phase_is_custom', () {
      // Arrange: phases the engine has never heard of; only the first one asks
      // for a change, so the engine can move to the second only because its
      // current state told it to.
      final second = _FakeHandOverPhase('second');
      final first = _FakeHandOverPhase('first', next: second);
      final (engine, listener) = _engineIn(first);

      // Act
      engine.start();

      // Assert
      expect(engine.matchState, same(second));
      expect(first.requests, ['start']);
      expect(second.requests, isEmpty);
      expect(listener.events.single, isA<MatchStateChanged>());
      expect((listener.events.single as MatchStateChanged).state, 'second');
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

/// Records the phases a state asks to move to, without any engine.
final class _FakeRecordingTransition
    implements IStateTransition<FakeCell, int, FakeState> {
  final List<String> phases = [];

  @override
  void changeState(
    IMatchState<FakeCell, int, FakeState> next, [
    List<IDomainEvent> events = const [],
  ]) => phases.add(next.name);
}

/// A phase the engine does not know: it records each request it receives and,
/// when given a [next] phase, asks the transition to move the match there.
final class _FakeHandOverPhase implements _State {
  _FakeHandOverPhase(this.name, {this.next});

  @override
  final String name;

  final _State? next;
  final List<String> requests = [];

  bool _handle(
    String request,
    IStateTransition<FakeCell, int, FakeState> transition,
  ) {
    requests.add(request);
    final target = next;
    if (target != null) transition.changeState(target);
    return true;
  }

  @override
  bool start(
    IStateTransition<FakeCell, int, FakeState> transition,
    MatchTimer? timer,
  ) => _handle('start', transition);

  @override
  bool play(
    IStateTransition<FakeCell, int, FakeState> transition,
    MoveCommand<FakeCell, int, FakeState> command,
    CommandHistory<MoveCommand<FakeCell, int, FakeState>>? history,
    MatchTimer? timer,
  ) => _handle('play', transition);

  @override
  bool pause(
    IStateTransition<FakeCell, int, FakeState> transition,
    MatchTimer? timer,
  ) => _handle('pause', transition);

  @override
  bool resume(
    IStateTransition<FakeCell, int, FakeState> transition,
    MatchTimer? timer,
  ) => _handle('resume', transition);

  @override
  bool undo(
    IStateTransition<FakeCell, int, FakeState> transition,
    CommandHistory<MoveCommand<FakeCell, int, FakeState>>? history,
    MatchTimer? timer,
  ) => _handle('undo', transition);

  @override
  bool redo(
    IStateTransition<FakeCell, int, FakeState> transition,
    CommandHistory<MoveCommand<FakeCell, int, FakeState>>? history,
    MatchTimer? timer,
  ) => _handle('redo', transition);

  @override
  bool canUndo(
    CommandHistory<MoveCommand<FakeCell, int, FakeState>>? history,
  ) => false;

  @override
  bool canRedo(
    CommandHistory<MoveCommand<FakeCell, int, FakeState>>? history,
  ) => false;
}
