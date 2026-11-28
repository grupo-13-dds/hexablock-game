import 'leaderboard_row_view.dart';

/// What the leaderboard screen draws: the games to pick from, the rankings
/// of the game picked (its overall one, or one per level), the rows of the
/// ranking picked, whether a read is under way, and a message (API-03).
///
/// Immutable data: the lists are copied. The presenter writes every text.
final class LeaderboardViewModel {
  /// Creates the view model.
  LeaderboardViewModel({
    required List<String> games,
    required this.game,
    required List<String> boards,
    required this.board,
    required List<LeaderboardRowView> rows,
    required this.busy,
    required this.message,
  }) : games = List.unmodifiable(games),
       boards = List.unmodifiable(boards),
       rows = List.unmodifiable(rows);

  /// The titles of the games, in menu order.
  final List<String> games;

  /// The index in [games] of the game shown.
  final int game;

  /// The rankings of the game shown: "Overall", or "Level 1", "Level 2"…
  final List<String> boards;

  /// The index in [boards] of the ranking shown.
  final int board;

  /// The rows of the ranking shown, from the first position down.
  final List<LeaderboardRowView> rows;

  /// Whether a read is under way.
  final bool busy;

  /// Why there are no rows ("No scores yet.", or the server unreachable);
  /// empty when the rows say it all.
  final String message;
}
