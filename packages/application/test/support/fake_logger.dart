import 'package:application/ports/i_logger.dart';

/// A logger that keeps every message, in order, for a test to read.
final class FakeLogger implements ILogger {
  /// The messages logged so far.
  final List<String> messages = [];

  @override
  void log(String message) => messages.add(message);
}
