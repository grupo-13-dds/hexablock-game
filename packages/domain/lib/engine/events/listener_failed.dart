import 'i_domain_event.dart';

/// A listener threw [error] while hearing [event].
///
/// Observer pattern: a message a session announces about itself. The session
/// catches the error, lets every other listener hear the event, finishes the
/// request, and then announces this, so a failing listener neither stops the
/// match nor is lost: a listener in the outer layers (a logger) can report
/// it. An error thrown while hearing this event is dropped, so a failing
/// listener cannot start an endless chain.
final class ListenerFailed implements IDomainEvent {
  /// Creates the event for the [error], with its [trace], that a listener
  /// threw while hearing [event].
  const ListenerFailed(this.error, this.trace, this.event);

  /// What the listener threw.
  final Object error;

  /// Where it was thrown.
  final StackTrace trace;

  /// The event the listener was hearing.
  final IDomainEvent event;

  @override
  String get name => 'ListenerFailed';
}
