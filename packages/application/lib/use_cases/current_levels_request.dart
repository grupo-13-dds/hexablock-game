/// The request of a use case that acts on its game's levels in use and
/// needs nothing else: refreshing them from the backend.
///
/// `IUseCase` always takes an input, and Dart has no unit type, so this
/// empty value stands for "the levels in use now", as
/// `CurrentProgressRequest` does for the progress: the use case reads them
/// through its `ILevelCopyRepository` port, under the game `main` gave it.
/// Immutable.
final class CurrentLevelsRequest {
  /// Creates the request.
  const CurrentLevelsRequest();
}
