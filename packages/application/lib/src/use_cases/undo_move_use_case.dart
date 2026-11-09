import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_state.dart';

import '../i_use_case.dart';
import '../session/game_session.dart';
import '../session/move_response.dart';
import '../session/session_request.dart';

/// Takes the last move of a match back.
///
/// Whether a game has undo is the domain's choice (`IUndoable`, §3.2 ISP): a
/// game without it answers `accepted: false`, with no condition on the game
/// here.
final class UndoMoveUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IUseCase<SessionRequest<TCell, TMove, TState>, MoveResponse<TState>> {
  /// Creates the use case.
  const UndoMoveUseCase();

  @override
  Future<MoveResponse<TState>> execute(
    SessionRequest<TCell, TMove, TState> input,
  ) async {
    final accepted = partsOf(input.session).engine.undoable?.undo() ?? false;
    return snapshotOf(input.session, accepted: accepted);
  }
}
