import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_state.dart';

import '../i_use_case.dart';
import '../session/game_session.dart';
import '../session/move_response.dart';
import '../session/session_request.dart';

/// Resumes a paused match; its timer counts again.
///
/// The current phase of the match decides whether it can be resumed (State
/// pattern in the domain). The request took effect when the phase changed.
final class ResumeGameUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IUseCase<SessionRequest<TCell, TMove, TState>, MoveResponse<TState>> {
  /// Creates the use case.
  const ResumeGameUseCase();

  @override
  Future<MoveResponse<TState>> execute(
    SessionRequest<TCell, TMove, TState> input,
  ) async {
    final engine = partsOf(input.session).engine;
    final before = engine.matchState;
    engine.resume();
    return snapshotOf(
      input.session,
      accepted: !identical(before, engine.matchState),
    );
  }
}
