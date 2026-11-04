import '../../board/hex_board.dart';
import '../../engine/i_game_state.dart';
import '../../shared/piece.dart';
import '../../shared/seeded_random.dart';
import 'color.dart';

/// Everything that changes during a Hexa Lines game: the board, the tray, the
/// score, the streak and the random source that deals the next tray.
///
/// Prototype pattern: [clone] deep-copies the board, the tray and the random
/// source, so undo, previews and replays never share state.
final class LinesState implements IGameState<Color, LinesState> {
  /// Creates a state; [tray] is copied, a null slot meaning a used piece.
  LinesState({
    required this.board,
    required List<Piece<Color>?> tray,
    required this.random,
    this.score = 0,
    this.streak = 0,
  }) : tray = List<Piece<Color>?>.of(tray);

  @override
  final HexBoard<Color> board;

  /// The offered pieces; null marks a slot already played.
  final List<Piece<Color>?> tray;

  /// Seeded source the next tray is dealt with, so games replay identically.
  final SeededRandom random;

  @override
  int score;

  /// Consecutive turns that cleared at least one line.
  int streak;

  @override
  LinesState clone() => LinesState(
    board: board.clone(),
    tray: [for (final piece in tray) piece?.clone()],
    random: random.clone(),
    score: score,
    streak: streak,
  );
}
