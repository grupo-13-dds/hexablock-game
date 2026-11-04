import 'i_domain_event.dart';

/// The match continued after a pause.
final class MatchResumed implements IDomainEvent {
  /// Creates the event.
  const MatchResumed();

  @override
  String get name => 'MatchResumed';
}
