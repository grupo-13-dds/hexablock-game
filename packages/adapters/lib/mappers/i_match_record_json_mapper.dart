/// Turns one game's states and moves into JSON and back, for its saved
/// match.
///
/// Strategy pattern: the strategy. `JsonFileSavedMatchRepository` is the
/// same for every game without levels and writes what a `MatchRecord`
/// shares (the timeline's shape, the phase, the move count, the time);
/// only a game knows the fields of its state (the board, the tray, the
/// generator's seed and step) and of its move, so each game brings its own
/// mapper, chosen in `main`, and the repository never asks which game it
/// keeps (AGENTS.md, rule 2). A mapper rebuilds a state from the game's own
/// factory, so it never names a concrete generator.
///
/// [version] is the format the mapper writes. Any change to what a mapper
/// writes, or to what the repository writes around it, must raise it: a
/// save in another version reads as nothing saved, so the game starts a new
/// match instead of misreading an old one.
abstract interface class IMatchRecordJsonMapper<TMove, TState> {
  /// The format version this mapper writes and reads.
  int get version;

  /// The JSON of [state].
  Map<String, Object?> stateToJson(TState state);

  /// The state [json] holds.
  ///
  /// Throws [FormatException] when [json] is not a state of this game.
  TState stateFromJson(Map<String, Object?> json);

  /// The JSON of [move].
  Map<String, Object?> moveToJson(TMove move);

  /// The move [json] holds.
  ///
  /// Throws [FormatException] when [json] is not a move of this game.
  TMove moveFromJson(Map<String, Object?> json);
}
