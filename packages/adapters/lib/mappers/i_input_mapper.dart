/// Turns what the player did on one game's screen into that game's move.
///
/// The mirror of `IViewModelMapper`: that one turns the match into what the
/// screen draws, this one turns the screen's input back into a move. The
/// screen names only the input, made of what its view model gave it (a
/// tray slot's index, a cell's key, a direction's index), so it never
/// builds a domain move itself, and another UI reuses the same mappers.
/// `MatchPresenter` runs every game the same way and asks the mapper `main`
/// gives it for the move, so no code asks which game it plays (AGENTS.md,
/// rule 2). Strategy pattern: the strategy.
///
/// [TState] is the game's state type, which the mapper reads to resolve
/// the input; [TInput] is what the game's screen sends; [TMove] is the game's
/// move, what the play use case is given.
abstract interface class IInputMapper<TState, TInput, TMove> {
  /// The move [input] stands for in [state], the match as the screen was
  /// last shown it.
  TMove toMove(TInput input, TState state);
}
