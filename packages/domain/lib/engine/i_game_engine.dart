import '../capabilities/i_move_counted.dart';
import '../capabilities/i_timed.dart';
import '../contracts/i_clonable.dart';
import 'events/i_domain_event_publisher.dart';
import 'i_game_state.dart';
import 'states/action_result.dart';
import 'states/i_match_action.dart';
import 'states/match_phase.dart';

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
  ActionResult dispatch(IMatchAction<TMove> action);

  /// Whether the history has a move to take back. The UI combines it with
  /// [phase] to enable its undo button: only playing accepts an undo.
  bool get canUndo;

  /// Whether the history has a taken-back move to put back. The UI combines
  /// it with [phase] to enable its redo button: only playing accepts a redo.
  bool get canRedo;

  /// The phase the match is in.
  MatchPhase get phase;

  /// A copy of the current game state: changing it changes nothing.
  TState copyState();
}
