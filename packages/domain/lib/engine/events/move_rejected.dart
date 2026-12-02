import 'i_match_event.dart';
import 'i_match_event_visitor.dart';

/// A request was refused, either by the rules or by the state of the match.
final class MoveRejected implements IMatchEvent {
  /// Creates the event with the [reason] given.
  const MoveRejected(this.reason);

  /// Why the request was refused.
  final String reason;

  @override
  String get name => 'MoveRejected';

  @override
  void accept(IMatchEventVisitor visitor) => visitor.visitRejected(this);
}
