import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_state.dart';

import '../i_use_case.dart';
import '../session/game_session.dart';
import '../session/move_response.dart';
import '../session/session_request.dart';

/// Plays the last taken-back move of a match again.
///
/// Whether a game has undo is the domain's choice (`IUndoable`, §3.2 ISP): a
/// game without it answers `accepted: false`, with no condition on the game
/// here.
final class RedoMoveUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IUseCase<SessionRequest<TCell, TMove, TState>, MoveResponse<TState>> {
  /// Creates the use case.
  const RedoMoveUseCase();

  @override
  Future<MoveResponse<TState>> execute(
    SessionRequest<TCell, TMove, TState> input,
  ) async {
    final accepted = partsOf(input.session).engine.undoable?.redo() ?? false;
    return snapshotOf(input.session, accepted: accepted);
  }
}
