import 'states/match_phase.dart';

/// A match as it is saved: everything needed to put it back, with no file
/// format.
///
/// The board history is a timeline: [states] holds every saved point
/// `s0 … sN` in order, [moves] the move that led from each one to the next
/// (`moves[i]` turns `states[i]` into `states[i + 1]`), and [done] says
/// where the match stands: [current] is `states[done]`. The moves before
/// [done] can be undone, the ones after it redone. A match with no history
/// (Lines, or one with no move yet) is one state and no move. Each state
/// holds its own generator and pieces, so the timeline also keeps what
/// comes next. [phase], [movesPlayed] and [elapsed] are the session's: the
/// match's phase, its move count and its playing time.
///
/// A timeline needs one state per move, not two, because a move's after
/// copy is always the next move's before copy: only a command changes the
/// board (the rule in `SavedMatchConverter`). If that ever stops being true, the
/// record becomes one before/after pair per move and the saved format's
/// version goes up.
///
/// It is a value: `SavedMatchConverter` makes it from a live match and builds a
/// match back from it, and each game's mapper in the adapters writes it to
/// JSON and reads it back. Nothing changes it, and nobody may change the
/// states it holds.
final class SavedMatch<TMove, TState> {
  /// Creates the record of a match whose timeline is [states] and [moves],
  /// standing at `states[done]`.
  ///
  /// Throws [ArgumentError] when there is not exactly one more state than
  /// moves, when [done] is outside the timeline, or when [movesPlayed] or
  /// [elapsed] is negative.
  SavedMatch({
    required List<TState> states,
    required List<TMove> moves,
    required this.done,
    required this.phase,
    required this.movesPlayed,
    required this.elapsed,
  }) : states = List.unmodifiable(states),
       moves = List.unmodifiable(moves) {
    if (states.length != moves.length + 1) {
      throw ArgumentError.value(
        states.length,
        'states',
        'must be one more than the ${moves.length} moves',
      );
    }
    if (done < 0 || done > moves.length) {
      throw ArgumentError.value(done, 'done', 'must be from 0 to the moves');
    }
    if (movesPlayed < 0) {
      throw ArgumentError.value(movesPlayed, 'movesPlayed', 'is negative');
    }
    if (elapsed.isNegative) {
      throw ArgumentError.value(elapsed, 'elapsed', 'is negative');
    }
  }

  /// Every saved point of the board, oldest first.
  final List<TState> states;

  /// The move between each saved point and the next one.
  final List<TMove> moves;

  /// How many of [moves] are played: the rest were taken back and can be
  /// redone.
  final int done;

  /// The phase the match was in.
  final MatchPhase phase;

  /// How many moves the player made, undo and redo left out.
  final int movesPlayed;

  /// The playing time so far.
  final Duration elapsed;

  /// The state the match stands at: `states[done]`.
  TState get current => states[done];
}
