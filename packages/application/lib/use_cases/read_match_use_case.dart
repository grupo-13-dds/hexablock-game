import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';

import '../i_use_case.dart';
import '../ports/i_active_match.dart';
import 'current_match_request.dart';
import 'match_snapshot.dart';

/// Reads the active match as it is now: a copy of its game state, its
/// phase, the moves played and the playing time.
///
/// A query: it changes nothing in the match. One generic class for every
/// variant (ARC-03); it is how a presenter learns what to draw without
/// ever holding the session (AGENTS.md, rule 9). The state is a copy, so
/// the reader may keep it while the match goes on.
///
/// [TMove] is read nowhere in the body; it is there to name the port's
/// session, `IGameSession<TCell, TMove, TState, TEvent>`, which has four type
/// parameters. Writing it as `IGameSession<TCell, Object, TState, TEvent>`
/// would
/// compile only through Dart's covariant generics, which are unsound for a
/// type the session takes as a parameter (AGENTS.md, rule 7).
final class ReadMatchUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
>
    implements IUseCase<CurrentMatchRequest, MatchSnapshot<TState>> {
  /// Creates the query over the match [_match] holds.
  const ReadMatchUseCase(this._match);

  final IActiveMatch<IGameSession<TCell, TMove, TState, TEvent>> _match;

  @override
  Future<MatchSnapshot<TState>> execute(CurrentMatchRequest input) async {
    final session = _match.current;
    return MatchSnapshot(
      state: session.copyState(),
      phase: session.phase,
      moves: session.moves,
      elapsed: session.elapsed,
    );
  }
}
