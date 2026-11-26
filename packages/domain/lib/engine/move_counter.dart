import 'i_move_counter.dart';

/// Counts the moves the player has made in one match.
///
/// The session holds it as an [IMoveCounter] and is the only caller of
/// [increment], once per accepted move; everyone else (scoring policies,
/// rules, the outer layers) reads the count through `IMoveCounted`. It has
/// no way to go down and it is not part of a snapshot, so undo and redo
/// never change it (FIT-10).
final class MoveCounter implements IMoveCounter {
  /// Creates a counter with [moves] already made (a reopened saved match),
  /// none by default.
  ///
  /// Throws [ArgumentError] when [moves] is negative.
  MoveCounter({int moves = 0}) : _moves = moves {
    if (moves < 0) {
      throw ArgumentError.value(moves, 'moves', 'must not be negative');
    }
  }

  int _moves;

  @override
  int get moves => _moves;

  /// Adds the move just accepted.
  @override
  void increment() => _moves++;
}
