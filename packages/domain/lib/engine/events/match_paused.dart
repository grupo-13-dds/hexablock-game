import 'i_match_event.dart';
import 'i_match_event_visitor.dart';

/// The match was paused and its clock stopped.
final class MatchPaused implements IMatchEvent {
  /// Creates the event.
  const MatchPaused();

  @override
  String get name => 'MatchPaused';

  @override
  void accept(IMatchEventVisitor visitor) => visitor.visitPaused(this);
}
