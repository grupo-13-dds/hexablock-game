/// Where a started match is kept, so the use cases of the active match find
/// it.
///
/// Port: the application layer declares it, and an adapter implements it
/// together with `IActiveMatch` (`InMemoryActiveMatch`). Only the start of
/// a match needs it (`StartGameUseCase`), so the other use cases can read
/// the match but never replace it (Interface Segregation).
abstract interface class IActiveMatchHolder<TSession> {
  /// Keeps [session] as the active match; a later hold replaces it.
  void hold(TSession session);
}
