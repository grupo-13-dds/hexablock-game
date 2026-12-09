/// The texts of the home screen's featured cards, in the player's language
/// (APP-11).
///
/// An output port, as `IAccountTexts` is for the account: a card reads
/// them each time it is read, so the card shows the language chosen.
abstract interface class IFeaturedCardTexts {
  /// The status of an endless game.
  String get endless;

  /// The label of a best score.
  String get best;

  /// The label of the score a game aims for.
  String get goal;

  /// The status of a level-based game whose every level is won.
  String get everyLevelWon;

  /// The status of a level-based game whose next level is [number].
  String nextLevel(int number);

  /// The label of the level reached.
  String get level;

  /// Level [reached] of [total], as the level box shows it.
  String levelOf(int reached, int total);

  /// The label of the stars earned.
  String get stars;
}
