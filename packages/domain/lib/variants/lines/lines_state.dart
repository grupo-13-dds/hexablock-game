import '../../board/board.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/i_game_state.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/piece.dart';
import 'color.dart';
import 'lines_turn.dart';

/// Everything that changes during a Hexa Lines game: the board, the tray, the
/// score and the streak, and what decides the next tray: the piece source and
/// the random generator.
///
/// Prototype pattern: [clone] deep-copies the board, the tray, the used
/// slots, the piece source and the generator, so a copy of the state also
/// keeps which pieces come next, and undo, previews and replays never share
/// state.
final class LinesState implements IGameState<Color, LinesState> {
  /// Creates a state; [tray] and [usedSlots] are copied.
  LinesState({
    required this.board,
    required List<Piece<Color>> tray,
    required this.pieces,
    required this.random,
    Set<int> usedSlots = const {},
    this.score = 0,
    this.streak = 0,
    this.lastTurn = const LinesTurn(),
  }) : tray = List<Piece<Color>>.of(tray),
       usedSlots = Set<int>.of(usedSlots);

  /// Creates the starting state on [board]: [traySize] pieces dealt from
  /// [pieces] with [random], no score and no streak. The state keeps both,
  /// to deal every later tray.
  factory LinesState.initial({
    required Board<Color> board,
    required IPieceSource<Piece<Color>> pieces,
    required IRandomSource random,
    required int traySize,
  }) => LinesState(
    board: board,
    tray: [for (var i = 0; i < traySize; i++) pieces.next(random)],
    pieces: pieces,
    random: random,
  );

  @override
  final Board<Color> board;

  /// The pieces dealt to the tray, by slot. Every slot holds a piece; a slot
  /// in [usedSlots] holds the one already played from it.
  final List<Piece<Color>> tray;

  /// The slots already played since the tray was last dealt. A slot keeps
  /// its number, so the other pieces never move.
  final Set<int> usedSlots;

  /// Where the next trays come from.
  final IPieceSource<Piece<Color>> pieces;

  /// The match's generator: [pieces] draws from it (LIN-11).
  final IRandomSource random;

  @override
  int score;

  /// Consecutive turns that cleared at least one line.
  int streak;

  /// What the last turn did, for the scoring policy.
  LinesTurn lastTurn;

  @override
  LinesState clone() => LinesState(
    board: board.clone(),
    tray: [for (final piece in tray) piece.clone()],
    pieces: pieces.clone(),
    random: random.clone(),
    usedSlots: usedSlots,
    score: score,
    streak: streak,
    lastTurn: lastTurn,
  );
}
