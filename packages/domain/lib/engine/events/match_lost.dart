import '../game_result.dart';
import 'i_match_event.dart';
import 'i_match_event_visitor.dart';

/// The match was lost.
final class MatchLost implements IMatchEvent {
  /// Creates the event with the match's [result].
  const MatchLost(this.result);

  /// The result of the match, built by the rules: the score, the playing
  /// time and, for a variant with levels, the level and its stars.
  final GameResult result;

  @override
  String get name => 'MatchLost';

  @override
  void accept(IMatchEventVisitor visitor) => visitor.visitLost(this);
}
