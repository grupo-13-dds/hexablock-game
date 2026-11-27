import 'package:domain/engine/game_result.dart';

/// One row of a leaderboard: a player's [position], their [username] and
/// the [best] play that put them there.
///
/// Value Object: immutable. The play is a `GameResult`, the shape the game
/// keeps in its own progress, so a screen shows a row the way the game
/// shows its own bests (points, or stars and time) and never reads the
/// backend's metric names.
final class LeaderboardEntry {
  /// Creates the row.
  const LeaderboardEntry({
    required this.position,
    required this.username,
    required this.best,
    required this.achievedAt,
  });

  /// 1 for the first player; never two rows in the same position.
  final int position;

  /// The player's name.
  final String username;

  /// The player's best play of the stage.
  final GameResult best;

  /// When the backend kept that play.
  final DateTime achievedAt;
}
