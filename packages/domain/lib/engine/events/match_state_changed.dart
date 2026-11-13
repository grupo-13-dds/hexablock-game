import '../states/match_phase.dart';
import 'i_domain_event.dart';

/// The match moved to another phase, for example from playing to resolving.
///
/// The engine announces it every time a match state changes the phase, as
/// the first event of that change; the change's own events follow it. A
/// play is announced in this order:
///
/// 1. `MatchStateChanged(resolving)`;
/// 2. `MatchStateChanged` for the phase the turn leads to (playing, victory
///    or game over);
/// 3. the turn's own events (`PiecePlaced`, `LinesCleared`, ...), then
///    `PointsScored` when it earned points, then `MatchWon` or `MatchLost`
///    when it ended the match.
///
/// So the turn's events arrive when the match is already in its next phase:
/// a UI that locks input on resolving and unlocks it on the next phase
/// unlocks before it hears what the turn did, and has to queue its own
/// animations if it wants them to finish first.
final class MatchStateChanged implements IDomainEvent {
  /// Creates the event for [phase].
  const MatchStateChanged(this.phase);

  /// The phase the match is in now.
  final MatchPhase phase;

  @override
  String get name => 'MatchStateChanged';
}
