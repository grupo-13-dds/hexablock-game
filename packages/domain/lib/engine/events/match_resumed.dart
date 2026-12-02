import 'i_match_event.dart';
import 'i_match_event_visitor.dart';

/// The match continued after a pause.
final class MatchResumed implements IMatchEvent {
  /// Creates the event.
  const MatchResumed();

  @override
  String get name => 'MatchResumed';

  @override
  void accept(IMatchEventVisitor visitor) => visitor.visitResumed(this);
}
