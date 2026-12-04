import 'i_match_event.dart';
import 'i_match_event_visitor.dart';

/// The match left the menu and began.
final class MatchStarted implements IMatchEvent {
  /// Creates the event.
  const MatchStarted();

  @override
  String get name => 'MatchStarted';

  @override
  void accept(IMatchEventVisitor visitor) => visitor.visitStarted(this);
}
