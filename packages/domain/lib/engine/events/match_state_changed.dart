import '../states/match_phase.dart';
import 'i_domain_event.dart';

/// The match moved to another phase, for example from playing to resolving.
///
/// The session announces it every time a match state changes the phase, as
/// the last event of that change: the change's own events come first,
/// while the phase being left is still current. A play is announced in
/// this order:
///
/// 1. `MatchStateChanged(resolving)`;
/// 2. the turn's own events (`PiecePlaced`, `LinesCleared`, ...), then
///    `PointsScored` when it earned points, then `MatchWon` or `MatchLost`
///    when it ended the match, all heard in resolving;
/// 3. `MatchStateChanged` for the phase the turn leads to (playing, victory
///    or game over).
///
/// So a UI that locks input on resolving and unlocks it on the next phase
/// hears everything the turn did while input is still locked. Starting,
/// pausing and resuming follow the same rule: `MatchStarted`, `MatchPaused`
/// or `MatchResumed`, then the new phase.
final class MatchStateChanged implements IDomainEvent {
  /// Creates the event for [phase].
  const MatchStateChanged(this.phase);

  /// The phase the match is in now.
  final MatchPhase phase;

  @override
  String get name => 'MatchStateChanged';
}
