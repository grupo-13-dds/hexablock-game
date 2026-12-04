/// The request of a use case that acts on the player signed in on this
/// device and needs nothing else: reading who it is, or signing them out.
///
/// `IUseCase` always takes an input, and Dart has no unit type, so this
/// empty value stands for "the session kept now", as `CurrentProgressRequest` does
/// for the progress: the use case reads it through its `ITokenStore` and
/// `IPlayerNameStore` ports. Immutable.
final class CurrentSession {
  /// Creates the request.
  const CurrentSession();
}
