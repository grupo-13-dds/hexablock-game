import '../../board/board.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/i_game_state.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/piece.dart';
import '../../shared/piece_tray.dart';
import 'piece_color.dart';
import 'lines_turn.dart';

/// Everything that changes during a Hexa Lines game: the board, the tray, the
/// score and the streak, and what decides the next tray: the piece source and
/// the random generator.
///
/// Prototype pattern: [clone] deep-copies the board, the tray, the piece
/// source and the generator, so a copy of the state also keeps which pieces
/// come next, and undo, previews and replays never share state.
final class LinesState implements IGameState<PieceColor, LinesState> {
  /// Creates a state.
  LinesState({
    required this.board,
    required this.tray,
    required this.pieces,
    required this.random,
    int score = 0,
    int streak = 0,
    LinesTurn lastTurn = const LinesTurn(),
  }) : _score = score,
       _streak = streak,
       _lastTurn = lastTurn;

  /// Creates the starting state on [board]: [traySize] pieces dealt from
  /// [pieces] with [random], no score and no streak. The state keeps both,
  /// to deal every later tray.
  factory LinesState.initial({
    required Board<PieceColor> board,
    required IPieceSource<Piece<PieceColor>> pieces,
    required IRandomSource random,
    required int traySize,
  }) => LinesState(
    board: board,
    tray: PieceTray<Piece<PieceColor>>.dealt(traySize, pieces, random),
    pieces: pieces,
    random: random,
  );

  @override
  final Board<PieceColor> board;

  /// The pieces offered, and the slots played since the tray was last dealt.
  final PieceTray<Piece<PieceColor>> tray;

  /// Where the next trays come from.
  final IPieceSource<Piece<PieceColor>> pieces;

  /// The match's generator: [pieces] draws from it (LIN-11).
  final IRandomSource random;

  @override
  int get score => _score;
  int _score;

  /// Consecutive turns that cleared at least one line (LIN-08).
  int get streak => _streak;
  int _streak;

  /// What the last turn did, for the scoring policy.
  LinesTurn get lastTurn => _lastTurn;
  LinesTurn _lastTurn;

  @override
  void addPoints(int points) {
    if (points < 0) {
      throw ArgumentError.value(points, 'points', 'must not be negative');
    }
    _score += points;
  }

  /// Records that this turn's piece covered [cellsPlaced] cells (LIN-06).
  /// It starts the turn's record, so it is called before [cleared] or
  /// [clearedNothing], which finish it.
  void placed(int cellsPlaced) =>
      _lastTurn = LinesTurn(cellsPlaced: cellsPlaced);

  /// Records that this turn cleared [lineCount] lines together (LIN-07)
  /// and raises the streak (LIN-08).
  void cleared(int lineCount) {
    _streak++;
    _lastTurn = _lastTurn.withLinesCleared(lineCount);
  }

  /// Records that this turn cleared no line (LIN-07), which resets the
  /// streak (LIN-08). Like [cleared], it sets the turn's line count itself,
  /// so the turn never keeps the count of an earlier one.
  void clearedNothing() {
    _streak = 0;
    _lastTurn = _lastTurn.withLinesCleared(0);
  }

  @override
  LinesState clone() => LinesState(
    board: board.clone(),
    tray: tray.clone(),
    pieces: pieces.clone(),
    random: random.clone(),
    score: score,
    streak: streak,
    lastTurn: lastTurn,
  );
}
