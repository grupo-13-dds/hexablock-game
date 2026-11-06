import 'i_domain_event.dart';

/// The match moved to another phase, for example from playing to resolving.
///
/// The engine announces it every time a match state changes it, so a UI can
/// follow the whole lifecycle: lock input while a turn resolves, animate the
/// turn's events, and unlock when the match is playing again.
final class MatchStateChanged implements IDomainEvent {
  /// Creates the event for the phase named [state].
  const MatchStateChanged(this.state);

  /// The name of the phase the match is in now.
  final String state;

  @override
  String get name => 'MatchStateChanged';
}
