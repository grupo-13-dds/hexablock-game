import '../capabilities/i_move_counted.dart';
import '../capabilities/i_observable.dart';
import '../capabilities/i_pausable.dart';
import '../capabilities/i_timed.dart';
import '../contracts/i_clonable.dart';
import 'action_result.dart';
import 'i_game_state.dart';
import 'states/match_phase.dart';
import 'events/i_domain_event.dart';

/// One match as the outer layers see it: make requests, read the match.
///
/// Ownership: a session owns the match (its phase, the observers, the clock
/// and the move count) and holds an engine, which owns the board.
/// Interface Segregation: the outer layers hold this interface; the match
/// states hold `IMatchContext`, the other face of the same session.
/// Through this one, the only way to change the match is its requests, so
/// every change follows the match's rules and is announced. A session that
/// offers undo also implements `IUndoable` (`UndoableGameSession`); one that
/// does not (`GameSession`, for Lines) has no undo or redo request at all.
/// Every session can be paused and resumed ([IPausable]).
/// Observer pattern: the subject, through [IObservable]: it announces each
/// move's [TEvent]s, the match's events and its observers' failures on three
/// typed channels. It also reports the moves made ([IMoveCounted]) and the
/// playing time ([ITimed]).
abstract interface class IGameSession<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
>
    implements IPausable, IObservable<TEvent>, IMoveCounted, ITimed {
  /// Starts the match. Each request gives back its [ActionResult]: whether
  /// the match accepted it in its phase and, if not, the reason.
  ActionResult start();

  /// Plays [move].
  ActionResult play(TMove move);

  /// The phase the match is in.
  MatchPhase get phase;

  /// A copy of the current game state: changing it changes nothing.
  TState copyState();
}
