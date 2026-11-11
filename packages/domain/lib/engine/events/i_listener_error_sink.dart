import 'i_domain_event.dart';

/// Where the engine reports an error a listener threw while hearing an
/// event.
///
/// A port: the engine cannot know what to do with a listener's error (log
/// it, show it, count it), so whoever assembles the match decides by passing
/// an implementation. The engine keeps no error and throws none on a
/// listener's behalf: a failing listener never changes what an action
/// returns nor what the other listeners hear.
abstract interface class IListenerErrorSink {
  /// Takes the [error] a listener threw, with its [trace], while hearing
  /// [event]. Must not throw.
  void report(Object error, StackTrace trace, IDomainEvent event);
}
