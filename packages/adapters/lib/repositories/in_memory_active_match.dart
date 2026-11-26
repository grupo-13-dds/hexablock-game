import 'package:application/ports/i_active_match.dart';
import 'package:application/ports/i_active_match_holder.dart';

/// The active match of one game, kept in memory while the app runs: the
/// match its start use case held last.
///
/// It implements both ports: `StartGameUseCase` holds a new match in it, and
/// the use cases of the active match read it back. `main` builds one per
/// game, typed by that game's session, so Merge's and Fit's slots hold an
/// `UndoableGameSession` and Lines' a `GameSession`. A later hold replaces
/// the earlier match.
final class InMemoryActiveMatch<TSession>
    implements IActiveMatch<TSession>, IActiveMatchHolder<TSession> {
  _IMatchSlot<TSession> _slot = _NoMatch<TSession>();

  @override
  TSession get current => _slot.session;

  @override
  void hold(TSession session) => _slot = _HeldMatch<TSession>(session);
}

/// What the slot holds: a match, or none yet.
///
/// State pattern: the slot answers [session] by the state it is in, so
/// "no match yet" is a state of its own and never a missing value.
abstract interface class _IMatchSlot<TSession> {
  /// The match held.
  TSession get session;
}

/// The slot before any match was held.
///
/// Null Object pattern: it stands for "no match" and refuses to give one.
final class _NoMatch<TSession> implements _IMatchSlot<TSession> {
  @override
  TSession get session => throw StateError('no match was started yet');
}

/// The slot once a match was held.
final class _HeldMatch<TSession> implements _IMatchSlot<TSession> {
  _HeldMatch(this.session);

  @override
  final TSession session;
}
