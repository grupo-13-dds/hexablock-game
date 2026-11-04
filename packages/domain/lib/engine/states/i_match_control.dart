import '../events/i_domain_event.dart';
import '../outcome.dart';
import 'i_match_state.dart';

/// What the match states can ask the engine to do.
///
/// State pattern: the context seen by the states. The engine implements it with
/// a private class (D-10), so a state never touches the engine itself.
abstract interface class IMatchControl<TMove extends Object> {
  /// Runs one turn for [move] while the match is resolving, makes the state
  /// that [landOn] picks for its outcome the current one, then publishes the
  /// turn's events. Returns that state.
  IMatchState<TMove> playMove(
    TMove move,
    IMatchState<TMove> Function(Outcome outcome) landOn,
  );

  /// Takes the last move back; returns whether anything was undone.
  bool undoMove();

  /// Plays the last undone move again, exactly like [playMove]; returns the
  /// state it landed on, or null when there was nothing to redo.
  IMatchState<TMove>? redoMove(
    IMatchState<TMove> Function(Outcome outcome) landOn,
  );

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
