import '../capabilities/i_move_counted.dart';
import '../capabilities/i_timed.dart';
import '../contracts/i_clock.dart';
import '../contracts/i_clonable.dart';
import '../shared/i_game_variant_factory.dart';
import 'commands/i_move_history.dart';
import 'commands/move_command.dart';
import 'game_engine.dart';
import 'i_game_rules.dart';
import 'i_game_session.dart';
import 'i_game_state.dart';
import 'saved_match.dart';
import 'match_timer.dart';
import 'move_counter.dart';
import 'states/game_over_state.dart';
import 'states/i_match_state.dart';
import 'states/match_phase.dart';
import 'states/paused_state.dart';
import 'events/i_domain_event.dart';

/// Turns a live match into a [SavedMatch], and a saved match back into a live
/// match: the saved match's domain side.
///
/// One generic class for every game without levels (Lines, Merge): `main`
/// creates one per game with that game's factory, the clock and the
/// function that gives the history a match records its moves in (Merge's
/// session's own; for Lines, which has no undo, an empty one). Neither
/// session knows a match can be saved: this class reads what they already
/// show (`copyState`, `phase`, the move count, the time) and the history's
/// commands.
///
/// [restore] assembles a match the way `StartGameUseCase` does (counter,
/// timer, scoring and rules from the factory, an engine, the factory's
/// session), but from the saved match: the engine stands on its
/// current state, the counter and the timer start at its values, and the
/// first phase is `GameOverState` for a lost match and `PausedState` for
/// any other, so the player resumes it. It then refills the history with
/// commands already played (`MoveCommand.done`), so undo and redo work at
/// once. A won match is never saved, so no saved match is in victory.
///
/// Memento pattern: what a `StateMemento` holds is readable only by an
/// engine, and this class keeps it that way. To read a command's saved
/// points it restores them on a short-lived `GameEngine` and copies its
/// state; to make saved points from a saved match's states it builds a
/// short-lived engine on each state and captures it. These engines never
/// run a rule and never touch the match's own engine. The costs: this
/// class names the concrete `GameEngine`, as `StartGameUseCase` does to
/// build a match, and it makes one set of rules it never runs, because an
/// engine needs rules.
///
/// The timeline keeps one state per move because a command's after copy
/// is the next command's before copy. That holds because nothing outside a
/// command changes the engine's state: only `MoveCommand` calls `commit`
/// and `restore`. A change that happens by itself (a timer event, a tile
/// that falls on its own) must be a new request, handled by the current
/// phase and played as a command, or the saved timeline would skip it. A
/// test pins the rule; if it ever has to break, the saved match becomes one
/// before/after pair per move and the saved format's version goes up.
final class SavedMatchConverter<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent,
  TSession extends IGameSession<TCell, TMove, TState, TEvent>
> {
  /// Creates the converter for the game [_factory] makes, timing a restored
  /// match with [_clock] and reaching each match's history through
  /// [_historyOf].
  SavedMatchConverter(this._factory, this._clock, this._historyOf);

  final IGameVariantFactory<TCell, TMove, TPiece, TState, TEvent, TSession>
  _factory;
  final IClock _clock;
  final IMoveHistory<MoveCommand<TCell, TMove, TState, TEvent>> Function(
    TSession session,
  )
  _historyOf;

  /// Rules for the short-lived engines that open and make saved points;
  /// they never run.
  late final IGameRules<TCell, TMove, TState, TEvent> _keyRules = _rules(
    MoveCounter(),
    MatchTimer(_clock),
  );

  /// The record of [session] as it is now: its timeline, phase, move count
  /// and playing time.
  SavedMatch<TMove, TState> capture(TSession session) {
    final history = _historyOf(session);
    final done = history.done;
    final commands = [...done, ...history.undone];
    final opener = GameEngine<TCell, TMove, TState, TEvent>(
      _keyRules,
      session.copyState(),
    );
    TState open(StateMemento<TState> point) =>
        (opener..restore(point)).copyState();
    return SavedMatch<TMove, TState>(
      states: commands.isEmpty
          ? [session.copyState()]
          : [
              open(commands.first.before),
              for (final command in commands) open(command.after),
            ],
      moves: [for (final command in commands) command.move],
      done: done.length,
      phase: session.phase,
      movesPlayed: session.moves,
      elapsed: session.elapsed,
    );
  }

  /// A live match built from [savedMatch], paused (or over, when it was lost),
  /// with its undo history back.
  TSession restore(SavedMatch<TMove, TState> savedMatch) {
    final counter = MoveCounter(moves: savedMatch.movesPlayed);
    final timer = MatchTimer(_clock, elapsed: savedMatch.elapsed);
    final rules = _rules(counter, timer);
    final engine = GameEngine<TCell, TMove, TState, TEvent>(
      rules,
      savedMatch.current,
    );
    final session = _factory.createSession(
      engine,
      _firstPhase(savedMatch.phase),
      moveCounter: counter,
      timer: timer,
    );
    final points = [
      for (final state in savedMatch.states)
        GameEngine<TCell, TMove, TState, TEvent>(rules, state).capture(),
    ];
    final commands = [
      for (var i = 0; i < savedMatch.moves.length; i++)
        MoveCommand<TCell, TMove, TState, TEvent>.done(
          engine,
          savedMatch.moves[i],
          before: points[i],
          after: points[i + 1],
        ),
    ];
    _historyOf(session).refill(
      done: commands.sublist(0, savedMatch.done),
      undone: commands.sublist(savedMatch.done),
    );
    return session;
  }

  IGameRules<TCell, TMove, TState, TEvent> _rules(
    IMoveCounted moves,
    ITimed time,
  ) => _factory.createRules(
    _factory.createScoringPolicy(moves, time),
    moves,
    time,
  );

  IMatchState<TCell, TMove, TState> _firstPhase(MatchPhase phase) =>
      phase == MatchPhase.gameOver
      ? GameOverState<TCell, TMove, TState>()
      : PausedState<TCell, TMove, TState>();
}
