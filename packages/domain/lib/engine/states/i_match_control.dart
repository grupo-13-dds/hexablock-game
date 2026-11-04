import '../events/i_domain_event.dart';
import '../outcome.dart';
import 'i_match_state.dart';

/// What the match states can ask the engine to do.
///
/// State pattern: the context seen by the states. The engine implements it with
/// a private class (D-10), so a state never touches the engine itself.
abstract interface class IMatchControl<TMove extends Object> {
  /// Runs one turn for [move], publishes its events and returns the outcome.
  Outcome playMove(TMove move);

  /// Takes the last move back; returns whether anything was undone.
  bool undoMove();

  /// Plays the last undone move again; returns the outcome it led to, or null
  /// when there was nothing to redo.
  Outcome? redoMove();

  /// Starts the match clock, if the match has one.
  void startClock();

  /// Pauses the match clock, if the match has one.
  void pauseClock();

  /// Resumes the match clock, if the match has one.
  void resumeClock();

  /// Tells the listeners about [event].
  void announce(IDomainEvent event);

  /// Makes [next] the current match state right away, so listeners that react
  /// to an event already see it.
  void transition(IMatchState<TMove> next);
}
