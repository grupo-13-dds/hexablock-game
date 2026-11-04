import '../board/hex_board.dart';
import '../contracts/i_clonable.dart';

/// What every game state has: a board and a score.
///
/// Prototype pattern: implements [IClonable]. [TState] is the concrete state
/// type, so `clone()` returns it and the engine can keep mementos (D-37).
abstract interface class IGameState<TCell extends IClonable<TCell>, TState>
    implements IClonable<TState> {
  /// The board of the match.
  HexBoard<TCell> get board;

  /// The points earned so far.
  int get score;

  set score(int value);
}
