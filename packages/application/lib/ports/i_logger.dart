/// Where the application writes what it logs.
///
/// Port: the application layer declares it, and an adapter implements it
/// (the console, a file or a logging service), so no use case or aspect
/// knows where a message ends up. Aspects log around the use cases, an
/// adapter may log what it refuses to read (`JsonLevelCatalog`, FIT-17),
/// and `MatchSavingUseCase` logs a save it could not make, since that
/// failure must not fail the move (LIN-13, MRG-13); business code, the use
/// cases and the domain, never calls a logger (§3.5).
abstract interface class ILogger {
  /// Writes [message].
  void log(String message);
}
