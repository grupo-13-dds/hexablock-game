import '../../contracts/i_clonable.dart';
import '../events/i_domain_event.dart';
import '../i_game_state.dart';
import 'i_match_state.dart';

/// The one thing a match state may do to the match it belongs to: move it to
/// another phase.
///
/// State pattern: the narrow face of the context that the states talk
/// through, the role C++'s `friend` plays in the GoF example. The engine
/// implements it privately and hands it only to its states, so the method is
/// not part of the engine's public API and the UI cannot reach it.
abstract interface class IStateTransition<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// Sets the match state to [next] and announces [events] in it.
  ///
  /// The events are always heard in [next]: if [next] is a different phase,
  /// the match switches to it, announces a `MatchStateChanged`, then
  /// [events]. Passing the current state keeps it and only announces
  /// [events]; that is how a state announces a turn's events or a refusal
  /// without changing. Only the current state receives requests, so a state
  /// that passes `this` always passes the current one.
  void changeState(
    IMatchState<TCell, TMove, TState> next, [
    List<IDomainEvent> events,
  ]);
}
