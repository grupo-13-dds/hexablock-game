import '../../board/hex_board.dart';
import '../../engine/i_game_state.dart';
import '../../shared/fixed_piece_source.dart';
import '../../shared/piece.dart';
import '../../shared/seeded_random.dart';
import 'piece_id.dart';

/// Everything that changes during a Hexa Fit level: the figure, the tray, the
/// pieces still to come and the score (the stars, once won).
///
/// Prototype pattern: [clone] deep-copies the board, the tray and the piece
/// source, so undo puts the next piece back along with the board. The move
/// count and the time are not here on purpose: undo must not lower them
/// (FIT-10, FIT-11), so the history and the match timer keep them.
final class FitState implements IGameState<PieceId, FitState> {
  /// Creates a state; [tray] is copied, a null slot meaning an empty slot.
  FitState({
    required this.board,
    required List<Piece<PieceId>?> tray,
    required this.pieces,
    required this.random,
    this.score = 0,
  }) : tray = List<Piece<PieceId>?>.of(tray);

  /// Creates the starting state on [board], offering up to [traySize] pieces
  /// from [pieces]; slots with no piece left stay empty (FIT-04).
  factory FitState.initial({
    required HexBoard<PieceId> board,
    required FixedPieceSource<Piece<PieceId>> pieces,
    required SeededRandom random,
    required int traySize,
  }) => FitState(
    board: board,
    tray: [
      for (var i = 0; i < traySize; i++)
        pieces.remaining > 0 ? pieces.next(random) : null,
    ],
    pieces: pieces,
    random: random,
  );

  @override
  final HexBoard<PieceId> board;

  /// The offered pieces; null marks an empty slot.
  final List<Piece<PieceId>?> tray;

  /// The level's pieces still to be offered, in order.
  final FixedPieceSource<Piece<PieceId>> pieces;

  /// The random source the piece source is asked through. A fixed list
  /// ignores it; it is kept so Fit deals pieces through the same port as the
  /// other variants.
  final SeededRandom random;

  @override
  int score;

  /// Whether every piece has been placed (FIT-07).
  bool get isComplete =>
      pieces.remaining == 0 && tray.every((piece) => piece == null);

  @override
  FitState clone() => FitState(
    board: board.clone(),
    tray: [for (final piece in tray) piece?.clone()],
    pieces: pieces.clone(),
    random: random.clone(),
    score: score,
  );
}
