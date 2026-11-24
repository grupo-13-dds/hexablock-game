import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/i_game_state.dart';

import '../i_use_case.dart';
import 'apply_move_request.dart';

/// Plays a move in a match and gives back whether the match accepted it.
///
/// One generic class for every variant (ARC-03). The session decides: the
/// current phase and the rules accept the move or refuse it with a reason,
/// and the match announces what happened to its listeners. Nothing here
/// names a game.
final class ApplyMoveUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IUseCase<ApplyMoveRequest<TCell, TMove, TState>, ActionResult> {
  /// Creates the use case.
  const ApplyMoveUseCase();

  @override
  Future<ActionResult> execute(
    ApplyMoveRequest<TCell, TMove, TState> input,
  ) async => input.session.play(input.move);
}
