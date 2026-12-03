/// The request of a use case that acts on its game's progress saved on this
/// device and needs nothing else: syncing it with the backend.
///
/// `IUseCase` always takes an input, and Dart has no unit type, so this
/// empty value stands for "the progress saved now", as `CurrentMatchRequest` does
/// for the match: the use case reads it through its `IProgressRepository`
/// port, under the game `main` gave it. Immutable.
final class CurrentProgressRequest {
  /// Creates the request.
  const CurrentProgressRequest();
}
