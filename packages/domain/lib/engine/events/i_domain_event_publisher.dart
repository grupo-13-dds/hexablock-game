import 'i_domain_event_listener.dart';

/// Something that tells its listeners about events.
///
/// Observer pattern: the subject. The engine implements it; the rules stay pure
/// and return their events inside the turn result (D-34).
abstract interface class IDomainEventPublisher {
  /// Starts sending events to [listener].
  void subscribe(IDomainEventListener listener);

  /// Stops sending events to [listener].
  void unsubscribe(IDomainEventListener listener);
}
