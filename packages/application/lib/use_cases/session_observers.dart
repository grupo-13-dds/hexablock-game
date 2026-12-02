import 'package:domain/capabilities/i_observable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/engine/events/listener_failed.dart';

/// The observers every match of one game is connected to, one list per
/// channel of the session.
///
/// Parameter Object: `main` builds one per game and gives it to the use
/// cases that create a match (`StartGameUseCase`, `OpenGameUseCase`), which
/// call [connect] on each new or reopened session before holding it, so
/// none of the observers misses an event. Observer pattern: [turns] hear
/// what each move did, [match] the match's own events and [failures] each
/// error an observer threw. [TEvent] is the game's event family, the type
/// of its turn channel. Immutable.
final class SessionObservers<TEvent extends IDomainEvent> {
  /// Creates the observers of each channel; the lists are copied.
  SessionObservers({
    required List<IObserver<TEvent>> turns,
    required List<IObserver<IMatchEvent>> match,
    required List<IObserver<ListenerFailed>> failures,
  }) : turns = List.unmodifiable(turns),
       match = List.unmodifiable(match),
       failures = List.unmodifiable(failures);

  /// What hears each move's events.
  final List<IObserver<TEvent>> turns;

  /// What hears the match's events: started, paused, won and the rest.
  final List<IObserver<IMatchEvent>> match;

  /// What hears each error an observer threw.
  final List<IObserver<ListenerFailed>> failures;

  /// Subscribes every observer to its channel of [session].
  void connect(IObservable<TEvent> session) {
    for (final observer in turns) {
      session.subscribeTurns(observer);
    }
    for (final observer in match) {
      session.subscribeMatch(observer);
    }
    for (final observer in failures) {
      session.subscribeFailures(observer);
    }
  }
}
