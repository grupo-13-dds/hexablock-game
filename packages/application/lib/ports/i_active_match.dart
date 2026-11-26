/// The match being played now, for the use cases that act on it.
///
/// Port: the application layer declares it, and an adapter keeps the match
/// (`InMemoryActiveMatch`), so the use cases own the match and no driving
/// adapter ever holds a domain session (AGENTS.md, rule 9). [TSession] is
/// the role a use case needs of the match: `IPausable` to pause it,
/// `IUndoable` to undo, `IGameSession` to play and read it. So a use case
/// that needs undo can only be given a match that can undo (§3.2).
abstract interface class IActiveMatch<TSession> {
  /// The match held last.
  ///
  /// Throws [StateError] when no match was held yet.
  TSession get current;
}
