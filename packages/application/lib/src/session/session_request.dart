import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_state.dart';

import 'game_session.dart';

/// The input of the use cases that only need the match: undo, redo, pause,
/// resume and save progress.
final class SessionRequest<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// Creates the request for [session].
  const SessionRequest(this.session);

  /// The match the request acts on.
  final GameSession<TCell, TMove, TState> session;

  @override
  String toString() => 'SessionRequest(${session.gameId.value})';
}
