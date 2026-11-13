import '../../board/board.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/i_game_state.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/piece.dart';
import 'piece_id.dart';

/// Everything that changes during a Hexa Fit level: the figure, the tray, the
/// pieces still to come and the score (the stars, once won). Like every
/// variant's state it holds a generator; Fit's pieces come in a fixed order,
/// so its match is given the one that never draws.
///
/// Prototype pattern: [clone] deep-copies the board, the tray, the used
/// slots, the piece source and the generator, so undo puts the next piece
/// back along with the board. The move count and the time are not here on
/// purpose: undo must not lower them (FIT-10, FIT-11).
final class FitState implements IGameState<PieceId, FitState> {
  /// Creates a state; [tray] and [usedSlots] are copied.
  FitState({
    required this.board,
    required List<Piece<PieceId>> tray,
    required this.pieces,
    required this.random,
    Set<int> usedSlots = const {},
    this.score = 0,
  }) : tray = List<Piece<PieceId>>.of(tray),
       usedSlots = Set<int>.of(usedSlots);

  /// Creates the starting state on [board], offering up to [traySize] pieces
  /// from [pieces], drawn with [random]; a level with fewer pieces gets a
  /// tray that short (FIT-04). The state keeps both, to refill the tray.
  factory FitState.initial({
    required Board<PieceId> board,
    required IPieceSource<Piece<PieceId>> pieces,
    required int traySize,
    required IRandomSource random,
  }) => FitState(
    board: board,
    tray: [
      for (var i = 0; i < traySize && !pieces.isExhausted; i++)
        pieces.next(random),
    ],
    pieces: pieces,
    random: random,
  );

  @override
  final Board<PieceId> board;

  /// The pieces dealt to the tray, by slot. Every slot holds a piece; a slot
  /// in [usedSlots] holds the one already placed from it.
  final List<Piece<PieceId>> tray;

  /// The slots that stay empty: their piece was placed when the level had
  /// no piece left to refill them with (FIT-04). A slot keeps its number, so
  /// the other pieces never move.
  final Set<int> usedSlots;

  /// The level's pieces still to be offered, in order.
  final IPieceSource<Piece<PieceId>> pieces;

  /// The match's generator, handed to [pieces] on every refill.
  final IRandomSource random;

  @override
  int score;

  /// Whether every piece has been placed (FIT-07).
  bool get isComplete => pieces.isExhausted && usedSlots.length == tray.length;

  @override
  FitState clone() => FitState(
    board: board.clone(),
    tray: [for (final piece in tray) piece.clone()],
    pieces: pieces.clone(),
    random: random.clone(),
    usedSlots: usedSlots,
    score: score,
  );
}
