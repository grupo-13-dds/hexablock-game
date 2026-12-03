import 'package:application/ports/i_active_match.dart';
import 'package:application/ports/i_active_match_setter.dart';

/// An active-match slot kept in memory, for tests: it keeps every match it
/// was given, in order, so a test can see what a use case held.
final class FakeActiveMatch<TSession>
    implements IActiveMatch<TSession>, IActiveMatchSetter<TSession> {
  /// The matches held so far, in order; the last one is the current match.
  final List<TSession> held = [];

  @override
  TSession get current {
    if (held.isEmpty) throw StateError('no match was held yet');
    return held.last;
  }

  @override
  void replace(TSession session) => held.add(session);
}
