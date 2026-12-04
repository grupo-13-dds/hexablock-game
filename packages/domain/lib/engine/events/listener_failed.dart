import 'i_domain_event.dart';

/// An observer threw [error] while hearing [event].
///
/// Observer pattern: a message a session announces about itself, on its own
/// channel (`IObservable.subscribeFailures`). The session catches the error,
/// lets every other observer hear the event, finishes the request, and then
/// announces this, so a failing observer neither stops the match nor is
/// lost: an observer in the outer layers (a logger) can report it. An error
/// thrown while hearing this event is dropped, so a failing observer cannot
/// start an endless chain.
final class ListenerFailed implements IDomainEvent {
  /// Creates the event for the [error], with its [trace], that an observer
  /// threw while hearing [event].
  const ListenerFailed(this.error, this.trace, this.event);

  /// What the observer threw.
  final Object error;

  /// Where it was thrown.
  final StackTrace trace;

  /// The event the observer was hearing.
  final IDomainEvent event;

  @override
  String get name => 'ListenerFailed';
}
