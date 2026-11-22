import '../capabilities/i_move_counted.dart';

/// The match's move count, with the control only the engine uses.
///
/// Dependency Inversion: the engine holds this interface, not `MoveCounter`,
/// so whoever assembles a match injects the counter (a test injects a fake).
/// Interface Segregation: only the engine holds it as an [IMoveCounter], and
/// its `commit` is the only caller of [increment], once per accepted move.
/// Everyone else (scoring policies, rules, the outer layers) receives the
/// [IMoveCounted] it extends and can only read it. It has no way to go down,
/// and it is not part of a snapshot, so undo and redo never change it
/// (FIT-10).
abstract interface class IMoveCounter implements IMoveCounted {
  /// Adds the move just committed.
  void increment();
}
