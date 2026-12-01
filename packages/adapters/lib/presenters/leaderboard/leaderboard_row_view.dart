/// One row of the leaderboard as the screen draws it: the [position], the
/// [username], the [mark] already written, and whether it is the player
/// signed in on this device (API-03).
///
/// Immutable data.
final class LeaderboardRowView {
  /// Creates the row.
  const LeaderboardRowView({
    required this.position,
    required this.username,
    required this.mark,
    required this.isPlayer,
  });

  /// 1 for the first player.
  final int position;

  /// The player's name.
  final String username;

  /// The player's best play, written for the game: "900 points", or
  /// "3 stars, 0:40".
  final String mark;

  /// Whether this row is the player signed in on this device, so the
  /// screen highlights it.
  final bool isPlayer;
}
