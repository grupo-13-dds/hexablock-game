import '../../board/hex_board.dart';
import '../../contracts/i_mergeable.dart';
import '../../engine/i_game_state.dart';
import '../../shared/seeded_random.dart';

/// The mutable state of a Hexa Merge game: the board, the score and the seeded
/// random source that decides the spawns.
///
/// Prototype pattern: [clone] deep-copies the board and the random source, so
/// undo and redo replay exactly the same spawns.
final class MergeState<TTile extends IMergeable<TTile>>
    implements IGameState<TTile, MergeState<TTile>> {
  /// Creates a state on [board] whose spawns are drawn from [random].
  MergeState({required this.board, required this.random, this.score = 0});

  @override
  final HexBoard<TTile> board;

  @override
  int score;

  /// The reproducible source of every random choice of the game.
  final SeededRandom random;

  @override
  MergeState<TTile> clone() => MergeState<TTile>(
    board: board.clone(),
    random: random.clone(),
    score: score,
  );
}
