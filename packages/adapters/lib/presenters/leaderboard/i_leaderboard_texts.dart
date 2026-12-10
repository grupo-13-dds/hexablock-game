/// The texts the leaderboard presenter shows, in the player's language
/// (APP-11).
///
/// An output port, as `IAccountTexts` is for the account: the app gives
/// each text in the language chosen.
abstract interface class ILeaderboardTexts {
  /// Said when a ranking has no score yet.
  String get noScores;

  /// The name of the one ranking of an endless game.
  String get overall;

  /// The name of the ranking of level [number].
  String levelRanking(int number);

  /// Said when the ranking could not be read.
  String get unreadable;

  /// Said when the server cannot be reached.
  String get offline;
}
