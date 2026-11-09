import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_state.dart';

import '../i_use_case.dart';
import '../session/game_session.dart';
import '../session/move_response.dart';
import '../session/session_request.dart';

/// Pauses a match; its timer stops counting.
///
/// The current phase of the match decides whether it can be paused (State
/// pattern in the domain). The request took effect when the phase changed.
final class PauseGameUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IUseCase<SessionRequest<TCell, TMove, TState>, MoveResponse<TState>> {
  /// Creates the use case.
  const PauseGameUseCase();

  @override
  Future<MoveResponse<TState>> execute(
    SessionRequest<TCell, TMove, TState> input,
  ) async {
    final engine = partsOf(input.session).engine;
    final before = engine.matchState;
    engine.pause();
    return snapshotOf(
      input.session,
      accepted: !identical(before, engine.matchState),
    );
  }
}
