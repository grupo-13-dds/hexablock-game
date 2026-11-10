import '../../board/hex_board.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/i_game_state.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/piece.dart';
import 'color.dart';

/// Everything that changes during a Hexa Lines game: the board, the tray, the
/// score and the streak. The generator that deals the next tray is the
/// engine's, not part of the state; the engine's snapshots copy it.
///
/// Prototype pattern: [clone] deep-copies the board and the tray, so undo,
/// previews and replays never share state.
final class LinesState implements IGameState<Color, LinesState> {
  /// Creates a state; [tray] is copied, a null slot meaning a used piece.
  LinesState({
    required this.board,
    required List<Piece<Color>?> tray,
    this.score = 0,
    this.streak = 0,
  }) : tray = List<Piece<Color>?>.of(tray);

  /// Creates the starting state on [board]: [traySize] pieces dealt from
  /// [pieces] with [random], no score and no streak.
  factory LinesState.initial({
    required HexBoard<Color> board,
    required IPieceSource<Piece<Color>> pieces,
    required IRandomSource random,
    required int traySize,
  }) => LinesState(
    board: board,
    tray: [for (var i = 0; i < traySize; i++) pieces.next(random)],
  );

  @override
  final HexBoard<Color> board;

  /// The offered pieces; null marks a slot already played.
  final List<Piece<Color>?> tray;

  @override
  int score;

  /// Consecutive turns that cleared at least one line.
  int streak;

  @override
  LinesState clone() => LinesState(
    board: board.clone(),
    tray: [for (final piece in tray) piece?.clone()],
    score: score,
    streak: streak,
  );
}
