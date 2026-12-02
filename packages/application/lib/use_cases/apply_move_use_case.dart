import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';

import '../i_use_case.dart';
import '../ports/i_active_match.dart';

/// Plays a move in the active match and gives back whether the match
/// accepted it.
///
/// One generic class for every variant (ARC-03). It finds the match through
/// its `IActiveMatch` port, so its input is the move alone. The session
/// decides: the current phase and the rules accept the move or refuse it
/// with a reason, and the match announces what happened to its listeners.
/// Nothing here names a game.
final class ApplyMoveUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
>
    implements IUseCase<TMove, ActionResult> {
  /// Creates the use case, playing in the match [_match] holds.
  const ApplyMoveUseCase(this._match);

  final IActiveMatch<IGameSession<TCell, TMove, TState, TEvent>> _match;

  @override
  Future<ActionResult> execute(TMove input) async => _match.current.play(input);
}
