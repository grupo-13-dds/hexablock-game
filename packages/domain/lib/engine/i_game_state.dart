import '../board/board.dart';
import '../contracts/i_clonable.dart';

/// What every game state has: a board and a score.
///
/// Prototype pattern: implements [IClonable]. [TState] is the concrete state
/// type, so `clone()` returns it and the engine can keep mementos.
abstract interface class IGameState<TCell extends IClonable<TCell>, TState>
    implements IClonable<TState> {
  /// The board of the match.
  Board<TCell> get board;

  /// The points earned so far.
  int get score;

  /// Adds [points] to [score]. The turn template calls it once per turn
  /// with the points the scoring policy gave, so the score only grows
  /// through the state itself and nothing outside it sets the number.
  void addPoints(int points);
}
