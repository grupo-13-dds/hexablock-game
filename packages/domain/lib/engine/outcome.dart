/// How a match stands after a turn.
enum Outcome {
  /// The match goes on.
  playing,

  /// The player has won.
  won,

  /// The player has lost.
  lost,
}
