import '../engine/events/i_domain_event.dart';
import '../engine/events/i_match_event.dart';
import '../engine/events/i_observer.dart';
import '../engine/events/listener_failed.dart';

/// The capability of telling observers what happens in a match, on three
/// typed channels.
///
/// Observer pattern: the subject. Every session has it, through
/// `IGameSession`; the rules stay pure and return their events inside the
/// turn result, and the session announces them after the move is
/// committed. The channels:
///
/// - turns: the events of the game's own family ([TEvent], such as
///   `ILinesEvent`), what each move did on the board;
/// - match: the events every game shares ([IMatchEvent]): started, paused,
///   resumed, a refused request, an undo or a redo, won and lost;
/// - failures: a [ListenerFailed] for each error an observer threw.
///
/// A move is heard in order: its turn events first, then `MatchWon` or
/// `MatchLost` when it ended the match. An observer that throws neither
/// stops the request nor the other observers.
abstract interface class IObservable<TEvent extends IDomainEvent> {
  /// Starts telling [observer] what each move did.
  void subscribeTurns(IObserver<TEvent> observer);

  /// Stops telling [observer] what each move did.
  void unsubscribeTurns(IObserver<TEvent> observer);

  /// Starts telling [observer] the match's events.
  void subscribeMatch(IObserver<IMatchEvent> observer);

  /// Stops telling [observer] the match's events.
  void unsubscribeMatch(IObserver<IMatchEvent> observer);

  /// Starts telling [observer] each error another observer threw.
  void subscribeFailures(IObserver<ListenerFailed> observer);

  /// Stops telling [observer] each error another observer threw.
  void unsubscribeFailures(IObserver<ListenerFailed> observer);
}
