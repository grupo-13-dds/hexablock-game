import '../../board/hex_board.dart';
import '../../contracts/i_mergeable.dart';
import '../../engine/i_game_state.dart';

/// The mutable state of a Hexa Merge game: the board and the score. The
/// generator that decides the spawns is the engine's, not part of the state;
/// the engine's snapshots copy it, so undo and redo give the same spawns.
///
/// Prototype pattern: [clone] deep-copies the board.
final class MergeState<TTile extends IMergeable<TTile>>
    implements IGameState<TTile, MergeState<TTile>> {
  /// Creates a state on [board] with [score] points.
  MergeState({required this.board, this.score = 0});

  @override
  final HexBoard<TTile> board;

  @override
  int score;

  @override
  MergeState<TTile> clone() =>
      MergeState<TTile>(board: board.clone(), score: score);
}
