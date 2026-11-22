import '../game_result.dart';
import 'i_domain_event.dart';

/// The match was lost.
final class MatchLost implements IDomainEvent {
  /// Creates the event with the match's [result].
  const MatchLost(this.result);

  /// The result of the match, built by the rules: the score, the playing
  /// time and, for a variant with levels, the level and its stars.
  final GameResult result;

  @override
  String get name => 'MatchLost';
}
