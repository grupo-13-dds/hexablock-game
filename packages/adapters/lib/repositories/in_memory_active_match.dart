import 'package:application/ports/i_active_match.dart';
import 'package:application/ports/i_active_match_setter.dart';
import 'package:domain/shared/optional.dart';

/// The active match of one game, kept in memory while the app runs: the
/// match its start use case put in last.
///
/// It implements both ports: `StartGameUseCase` puts a new match in it, and
/// the use cases of the active match read it back. `main` builds one per
/// game, typed by that game's session, so Merge's and Fit's slots hold an
/// `UndoableGameSession` and Lines' a `GameSession`. A later `replace` drops
/// the earlier match. Before the first `replace` it holds nothing (an empty
/// `Optional`), and reading it then fails.
final class InMemoryActiveMatch<TSession>
    implements IActiveMatch<TSession>, IActiveMatchSetter<TSession> {
  Optional<TSession> _slot = Optional<TSession>.none();

  @override
  TSession get current => _slot.fold(
    some: (session) => session,
    none: () => throw StateError('no match was started yet'),
  );

  @override
  void replace(TSession session) => _slot = Optional.of(session);
}
