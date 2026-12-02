/// Where the application writes what it logs.
///
/// Port: the application layer declares it, and an adapter implements it
/// (the console, a file or a logging service), so no use case or aspect
/// knows where a message ends up. Two classes write to it. The logging
/// aspect (`LoggedUseCase`) logs every use case's run: its start, then its
/// result or the kind of error it threw, with the time it took (§3.5). So a
/// class that tolerates a failure on purpose (a sync that must not fail a
/// save) catches it silently: the aspect around the step that failed has
/// logged it, once. `ObserverFailureLogger` logs an observer that failed
/// during a match's event, which no use case sees. Business code, the use
/// cases and the domain, never calls a logger. (`JsonLevelCatalog` still
/// logs the levels it leaves out, until that is decided on its own.)
abstract interface class ILogger {
  /// Writes [message].
  void log(String message);
}
