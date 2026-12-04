/// The request of a use case that acts on the active match and needs
/// nothing else: pause, resume, undo, redo and reading the match.
///
/// `IUseCase` always takes an input, and Dart has no unit type, so this
/// empty value stands for "the match being played now": the use case finds
/// that match through its `IActiveMatch` port. Immutable.
final class CurrentMatchRequest {
  /// Creates the request.
  const CurrentMatchRequest();
}
