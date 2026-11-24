/// Where the application writes what it logs.
///
/// Port: the application layer declares it, and an adapter implements it
/// (the console, a file or a logging service), so no use case or aspect
/// knows where a message ends up. Only aspects log; business code never
/// calls a logger (§3.5).
abstract interface class ILogger {
  /// Writes [message].
  void log(String message);
}
