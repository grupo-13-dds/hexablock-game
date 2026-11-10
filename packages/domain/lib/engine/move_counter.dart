import '../capabilities/i_move_counted.dart';

/// Counts the moves the player has made in one match.
///
/// Only the engine holds it as a [MoveCounter]: its `commit` is the only
/// caller of [increment], once per accepted move. Everyone else (scoring
/// policies, rules, the outer layers) receives it as an [IMoveCounted] and
/// can only read it. It has no way to go down, and it is not part of a
/// snapshot, so undo and redo never change it (FIT-10).
final class MoveCounter implements IMoveCounted {
  int _moves = 0;

  @override
  int get moves => _moves;

  /// Adds the move just committed.
  void increment() => _moves++;
}
