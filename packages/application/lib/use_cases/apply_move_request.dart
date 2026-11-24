import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';

/// What it takes to play a move: the [session] of the match and the [move].
final class ApplyMoveRequest<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// Creates the request to play [move] in [session].
  const ApplyMoveRequest(this.session, this.move);

  /// The match to play in, through its `IGameSession` role.
  final IGameSession<TCell, TMove, TState> session;

  /// The move to play.
  final TMove move;
}
