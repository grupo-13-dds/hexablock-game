/// Writes log messages.
///
/// A port: only the logging aspect uses it, never a use case's own code
/// (§3.5). The adapters layer implements it.
abstract interface class ILogger {
  /// Logs an informative [message].
  void info(String message);

  /// Logs [message] about a failure caused by [error].
  void error(String message, Object error);
}
