import 'i_domain_event.dart';

/// Where a session reports an error a listener threw while hearing an
/// event.
///
/// A port: the session cannot know what to do with a listener's error (log
/// it, show it, count it), so whoever assembles the match decides by passing
/// an implementation. The session throws nothing on a listener's behalf: a
/// failing listener never changes what a request returns nor what the other
/// listeners hear.
abstract interface class IListenerErrorSink {
  /// Takes the [error] a listener threw, with its [trace], while hearing
  /// [event].
  ///
  /// It should not throw. If it does, the session still announces every
  /// event of the request to every listener, keeps what the request did, and
  /// then throws the sink's first error to the caller of the request.
  void report(Object error, StackTrace trace, IDomainEvent event);
}
