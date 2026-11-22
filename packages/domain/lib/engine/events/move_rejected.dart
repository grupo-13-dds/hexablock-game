import 'i_domain_event.dart';

/// A request was refused, either by the rules or by the state of the match.
final class MoveRejected implements IDomainEvent {
  /// Creates the event with the [reason] given.
  const MoveRejected(this.reason);

  /// Why the request was refused.
  final String reason;

  @override
  String get name => 'MoveRejected';
}
