import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_recorder.dart';
import 'package:domain/engine/states/match_phase.dart';

import '../i_use_case.dart';
import '../ports/i_active_match.dart';
import '../ports/i_saved_match_repository.dart';
import 'current_match.dart';

/// Keeps the active match as it now stands, so the player can come back to
/// it, or forgets it when it can no longer be come back to (LIN-13,
/// MRG-13, MRG-14). Gives back the phase it acted on.
///
/// Which phases can still be come back to is the domain's answer
/// (`MatchPhase.isKept`): a playing, paused or lost match is saved through
/// [ISavedMatchRepository], so a lost one reopens on its game-over screen
/// until a new game replaces it; a won one is cleared, so the next opening
/// starts a new game. A save or a clear that fails throws, unchanged.
///
/// One class for every game without levels: `main` builds one per game with
/// that game's active-match slot, recorder and saved-match port, and hands
/// it, wrapped in `LoggedUseCase`, to that game's
/// `KeepMatchAfterActionUseCase`s. Its type parameters are the ones
/// [MatchRecorder] and [ISavedMatchRepository] already carry, so the
/// session it reads is the one the recorder captures.
final class KeepMatchUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent,
  TSession extends IGameSession<TCell, TMove, TState, TEvent>
>
    implements IUseCase<CurrentMatch, MatchPhase> {
  /// Creates the use case, keeping the match in [_match] in [_saves]
  /// through [_recorder].
  const KeepMatchUseCase(this._match, this._recorder, this._saves);

  final IActiveMatch<TSession> _match;
  final MatchRecorder<TCell, TMove, TPiece, TState, TEvent, TSession> _recorder;
  final ISavedMatchRepository<TMove, TState> _saves;

  @override
  Future<MatchPhase> execute(CurrentMatch input) async {
    final session = _match.current;
    final phase = session.phase;
    await (phase.isKept
        ? _saves.save(_recorder.capture(session))
        : _saves.clear());
    return phase;
  }
}
