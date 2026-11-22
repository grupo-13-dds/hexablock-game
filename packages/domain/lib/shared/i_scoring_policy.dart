/// Decides how many points a turn earns.
///
/// Strategy pattern: the strategy. Each variant has its own; the rules call it
/// from the turn template.
abstract interface class IScoringPolicy<TState> {
  /// The points earned by the turn that took the game from [before] to
  /// [after]. What the turn did is in [after]: each variant's rules record it
  /// in their state (Lines and Merge in `lastTurn`), so no policy tells
  /// events apart by type.
  int pointsFor(TState before, TState after);
}
