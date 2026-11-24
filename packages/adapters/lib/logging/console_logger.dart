import 'package:application/ports/i_logger.dart';

/// Writes each log message to the console, tagged `[hexablock]`.
///
/// Adapter pattern: the adapter that puts the application's [ILogger] port
/// on the console (`print`), which `flutter run` and the IDE both show.
/// `main` gives it to every `LoggedUseCase`, the logging aspect (AOP-01).
final class ConsoleLogger implements ILogger {
  /// Creates the logger.
  const ConsoleLogger();

  @override
  void log(String message) => print('[hexablock] $message');
}
