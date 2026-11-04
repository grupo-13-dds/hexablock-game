import 'i_domain_event.dart';

/// Someone who wants to hear about the events of a match.
///
/// Observer pattern: the observer.
abstract interface class IDomainEventListener {
  /// Called once for each event, in the order the events happened.
  void onEvent(IDomainEvent event);
}
