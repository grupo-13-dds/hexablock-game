import 'i_domain_event.dart';

/// A turn earned points.
///
/// Announced while the turn is still being resolved, after the turn's own
/// events, so a UI can show "+[points]" with the animation of the turn.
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
