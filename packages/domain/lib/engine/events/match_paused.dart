import 'i_domain_event.dart';

/// The match was paused and its clock stopped.
final class MatchPaused implements IDomainEvent {
  /// Creates the event.
  const MatchPaused();

  @override
  String get name => 'MatchPaused';
}
