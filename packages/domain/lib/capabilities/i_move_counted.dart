/// The capability of reporting how many moves the player has made.
///
/// Interface Segregation: a scoring policy that rates a game by its moves
/// reads only this, not the session's counter that keeps the moves.
abstract interface class IMoveCounted {
  /// The moves made so far. Undo never lowers it and redo never raises it;
  /// only a new move adds one.
  int get moves;
}
