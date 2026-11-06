import 'i_domain_event.dart';

/// The match ended in defeat.
final class MatchLost implements IDomainEvent {
  /// Creates the event with the final [score].
  const MatchLost(this.score);

  /// The score when the match was lost.
  final int score;

  @override
  String get name => 'MatchLost';
}
