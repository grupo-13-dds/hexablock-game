import 'i_domain_event.dart';

/// A turn earned points.
///
/// Announced after the turn's own events and before `MatchWon` or
/// `MatchLost`, so a UI can show "+[points]" with the animation of the
/// turn. By then the match has already left resolving: the
/// `MatchStateChanged` of the turn's next phase comes first (see
/// `MatchStateChanged` for the whole order).
final class PointsScored implements IDomainEvent {
  /// Creates the event for [points] earned, bringing the score to [score].
  const PointsScored(this.points, this.score);

  /// The points the turn earned, after every bonus.
  final int points;

  /// The score after the turn.
  final int score;

  @override
  String get name => 'PointsScored';
}
