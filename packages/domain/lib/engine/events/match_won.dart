import 'i_domain_event.dart';

/// The match ended in victory.
final class MatchWon implements IDomainEvent {
  /// Creates the event with the final [score].
  const MatchWon(this.score);

  /// The score when the match was won.
  final int score;

  @override
  String get name => 'MatchWon';
}
