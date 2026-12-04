/// Where a started match is put, replacing the one before, so the use
/// cases of the active match find it.
///
/// Port: the application layer declares it, and an adapter implements it
/// together with `IActiveMatch` (`InMemoryActiveMatch`). Only the start of
/// a match needs it (`StartGameUseCase`), so the other use cases can read
/// the match but never replace it (Interface Segregation).
abstract interface class IActiveMatchSetter<TSession> {
  /// Makes [session] the active match, in place of the one before.
  void replace(TSession session);
}
