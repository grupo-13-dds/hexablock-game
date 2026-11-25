import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';

import '../i_use_case.dart';
import '../ports/i_active_match.dart';
import 'current_match.dart';
import 'match_snapshot.dart';

/// Reads the active match as it is now: a copy of its game state, its
/// phase, the moves played and the playing time.
///
/// A query: it changes nothing in the match. One generic class for every
/// variant (ARC-03); it is how a presenter learns what to draw without
/// ever holding the session (AGENTS.md, rule 9). The state is a copy, so
/// the reader may keep it while the match goes on.
final class ReadMatchUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IUseCase<CurrentMatch, MatchSnapshot<TState>> {
  /// Creates the query over the match [_match] holds.
  const ReadMatchUseCase(this._match);

  final IActiveMatch<IGameSession<TCell, TMove, TState>> _match;

  @override
  Future<MatchSnapshot<TState>> execute(CurrentMatch input) async {
    final session = _match.current;
    return MatchSnapshot(
      state: session.copyState(),
      phase: session.phase,
      moves: session.moves,
      elapsed: session.elapsed,
    );
  }
}
