import 'i_move_counter.dart';

/// Counts the moves the player has made in one match.
///
/// The session holds it as an [IMoveCounter] and is the only caller of
/// [increment], once per accepted move; everyone else (scoring policies,
/// rules, the outer layers) reads the count through `IMoveCounted`. It has
/// no way to go down and it is not part of a snapshot, so undo and redo
/// never change it (FIT-10).
final class MoveCounter implements IMoveCounter {
  int _moves = 0;

  @override
  int get moves => _moves;

  /// Adds the move just accepted.
  @override
  void increment() => _moves++;
}
