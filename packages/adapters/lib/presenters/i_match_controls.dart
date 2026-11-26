/// What a match screen can do to its match: play, pause, resume and read
/// the clock.
///
/// The presenter's input port, as `IMatchView` is its output port: a screen
/// holds this and sends the player's actions through it, named only by the
/// game's input type, so it never builds a domain move or reaches a use
/// case. `MatchPresenter` implements it for every game.
///
/// [TInput] is what the game's screen sends: `LinesInput`, `MergeInput`,
/// `FitInput`.
abstract interface class IMatchControls<TInput> {
  /// Plays the move [input] stands for; whether the match accepted it.
  Future<bool> play(TInput input);

  /// Pauses the match; the paused time is not counted.
  Future<void> pause();

  /// Resumes a paused match.
  Future<void> resume();

  /// The match's playing time now, paused time excluded.
  Future<Duration> elapsed();
}
