import '../../engine/events/i_domain_event.dart';

/// The last tray piece was placed and a new tray was dealt.
///
/// Observer pattern: an event the session publishes to its listeners.
final class TrayRefilled implements IDomainEvent {
  /// Creates the event.
  const TrayRefilled();

  @override
  String get name => 'TrayRefilled';
}
