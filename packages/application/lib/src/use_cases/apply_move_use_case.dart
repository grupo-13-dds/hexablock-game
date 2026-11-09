import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_state.dart';

import '../i_use_case.dart';
import '../session/apply_move_request.dart';
import '../session/game_session.dart';
import '../session/move_response.dart';

/// Plays one move in a match and returns how the match stands.
///
/// Whether the move is legal is decided by the variant's rules in the domain
/// (`IGameRules.validate`); this use case only hands the move to the engine.
final class ApplyMoveUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IUseCase<ApplyMoveRequest<TCell, TMove, TState>, MoveResponse<TState>> {
  /// Creates the use case.
  const ApplyMoveUseCase();

  @override
  Future<MoveResponse<TState>> execute(
    ApplyMoveRequest<TCell, TMove, TState> input,
  ) async {
    final accepted = partsOf(input.session).engine.play(input.move);
    return snapshotOf(input.session, accepted: accepted);
  }
}
