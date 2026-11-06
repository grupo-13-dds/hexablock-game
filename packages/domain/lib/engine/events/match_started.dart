import 'i_domain_event.dart';

/// The match left the menu and began.
final class MatchStarted implements IDomainEvent {
  /// Creates the event.
  const MatchStarted();

  @override
  String get name => 'MatchStarted';
}
