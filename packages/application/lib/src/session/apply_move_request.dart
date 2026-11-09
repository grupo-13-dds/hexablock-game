import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_state.dart';

import 'game_session.dart';

/// The input of `ApplyMoveUseCase`: the match and the move to play in it.
final class ApplyMoveRequest<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// Creates the request to play [move] in [session].
  const ApplyMoveRequest(this.session, this.move);

  /// The match to play in.
  final GameSession<TCell, TMove, TState> session;

  /// The move to play.
  final TMove move;

  @override
  String toString() => 'ApplyMoveRequest(${session.gameId.value}, $move)';
}
