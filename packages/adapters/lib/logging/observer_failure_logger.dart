import 'package:application/ports/i_logger.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/engine/events/listener_failed.dart';

/// Writes each error a match's observer threw to the log.
///
/// Observer pattern: an observer of the session's failure channel, which
/// `main` gives the use cases that create a match. It logs the event the
/// observer was hearing and the error's kind only, never its text, like
/// every log line of the app.
final class ObserverFailureLogger implements IObserver<ListenerFailed> {
  /// Creates the observer that writes to [_logger].
  const ObserverFailureLogger(this._logger);

  final ILogger _logger;

  @override
  void onEvent(ListenerFailed event) => _logger.log(
    'An observer failed on ${event.event.name}: ${event.error.runtimeType}',
  );
}
