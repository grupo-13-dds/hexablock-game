// TEMPORARY(cli): see docs/TEMPORARY.md
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_listener_error_sink.dart';

/// Prints an error a listener threw, so the terminal session goes on and the
/// player still sees that something failed.
final class PrintingListenerErrorSink implements IListenerErrorSink {
  /// Creates the sink printing to [_out].
  const PrintingListenerErrorSink(this._out);

  final StringSink _out;

  @override
  void report(Object error, StackTrace trace, IDomainEvent event) {
    _out.writeln('  ! a listener failed on ${event.name}: $error');
  }
}
