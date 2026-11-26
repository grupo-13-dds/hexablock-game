import 'package:application/ports/i_active_match.dart';
import 'package:application/ports/i_active_match_holder.dart';
import 'package:domain/shared/optional.dart';

/// The active match of one game, kept in memory while the app runs: the
/// match its start use case held last.
///
/// It implements both ports: `StartGameUseCase` holds a new match in it, and
/// the use cases of the active match read it back. `main` builds one per
/// game, typed by that game's session, so Merge's and Fit's slots hold an
/// `UndoableGameSession` and Lines' a `GameSession`. A later hold replaces
/// the earlier match. Before the first hold it holds nothing (an empty
/// `Optional`), and reading it then fails.
final class InMemoryActiveMatch<TSession>
    implements IActiveMatch<TSession>, IActiveMatchHolder<TSession> {
  Optional<TSession> _slot = Optional<TSession>.none();

  @override
  TSession get current => _slot.fold(
    some: (session) => session,
    none: () => throw StateError('no match was started yet'),
  );

  @override
  void hold(TSession session) => _slot = Optional.of(session);
}
