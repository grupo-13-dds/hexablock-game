import '../capabilities/i_move_counted.dart';
import '../capabilities/i_timed.dart';
import '../contracts/i_clonable.dart';
import 'events/i_domain_event_publisher.dart';
import 'i_game_state.dart';
import 'states/action_result.dart';
import 'states/match_action.dart';

/// The engine's face for the outer layers: send actions, read the match.
///
/// Interface Segregation: the outer layers hold this interface; the match
/// states and commands hold `IMatchContext`, the other face of the same
/// engine. Through this one, the only way to change the match is
/// [dispatch], so undo and redo follow the match's rules and are announced;
/// it exposes no history. Observer pattern: the subject, through
/// [IDomainEventPublisher]. It also reports the moves made ([IMoveCounted])
/// and the playing time ([ITimed]).
abstract interface class IGameEngine<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IDomainEventPublisher, IMoveCounted, ITimed {
  /// Hands [action] to the match and gives back its [ActionResult]: whether
  /// it was accepted and, if not, the reason.
  ActionResult dispatch(MatchAction<TMove> action);

  /// Whether an undo would be accepted now.
  bool get canUndo;

  /// Whether a redo would be accepted now.
  bool get canRedo;

  /// The name of the phase the match is in: menu, playing, resolving,
  /// paused, victory or game over.
  String get phase;

  /// A copy of the current game state: changing it changes nothing.
  TState copyState();
}
