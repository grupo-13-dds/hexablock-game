import 'i_move_counter.dart';

/// Counts the moves the player has made in one match.
///
/// The engine holds it as an [IMoveCounter]; everyone else receives it as an
/// `IMoveCounted` and can only read it.
final class MoveCounter implements IMoveCounter {
  int _moves = 0;

  @override
  int get moves => _moves;

  @override
  void increment() => _moves++;
}
