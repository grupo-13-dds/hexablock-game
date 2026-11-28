import '../../board/board.dart';
import '../../contracts/i_random_source.dart';
import '../../engine/i_game_state.dart';
import '../../shared/i_piece_source.dart';
import 'merge_tile.dart';
import 'merge_turn.dart';

/// The mutable state of a Hexa Merge game: the board and the score, and what
/// decides the next spawn: the tile source and the random generator.
///
/// Prototype pattern: [clone] deep-copies the board, the tile source and the
/// generator, so a copy of the state also keeps which tiles come next, and
/// undo and redo give the same spawns (MRG-10).
final class MergeState implements IGameState<MergeTile, MergeState> {
  /// Creates a state on [board] with [score] points.
  MergeState({
    required this.board,
    required this.pieces,
    required this.random,
    int score = 0,
    MergeTurn lastTurn = const MergeTurn(),
  }) : _score = score,
       _lastTurn = lastTurn;

  /// Creates the starting state on [board]: [startingTiles] tiles, each drawn
  /// from [pieces] and placed on an empty cell chosen with [random] (the tile
  /// first, then its cell). The state keeps both, to spawn every later tile.
  ///
  /// Throws [ArgumentError] when [startingTiles] is negative or exceeds the
  /// number of empty cells of [board].
  factory MergeState.initial({
    required Board<MergeTile> board,
    required IPieceSource<MergeTile> pieces,
    required IRandomSource random,
    required int startingTiles,
  }) {
    final empty = board.emptyCoords;
    if (startingTiles < 0 || startingTiles > empty.length) {
      throw ArgumentError.value(
        startingTiles,
        'startingTiles',
        'must be between 0 and ${empty.length}',
      );
    }
    for (var i = 0; i < startingTiles; i++) {
      final tile = pieces.next(random);
      board.place(empty.removeAt(random.nextInt(empty.length)), tile);
    }
    return MergeState(board: board, pieces: pieces, random: random);
  }

  @override
  final Board<MergeTile> board;

  /// Where the spawned tiles come from.
  final IPieceSource<MergeTile> pieces;

  /// The match's generator: it picks each spawned tile, through [pieces],
  /// and the cell it lands on (MRG-11).
  final IRandomSource random;

  @override
  int get score => _score;
  int _score;

  /// What the last turn did, for the scoring policy.
  MergeTurn get lastTurn => _lastTurn;
  MergeTurn _lastTurn;

  @override
  void addPoints(int points) {
    if (points < 0) {
      throw ArgumentError.value(points, 'points', 'must not be negative');
    }
    _score += points;
  }

  /// Records that the turn's slide produced the [merged] tiles, in the
  /// order they merged (MRG-07). The rules call it once per slide.
  void slid(List<MergeTile> merged) =>
      _lastTurn = MergeTurn(List.unmodifiable(merged));

  @override
  MergeState clone() => MergeState(
    board: board.clone(),
    pieces: pieces.clone(),
    random: random.clone(),
    score: score,
    lastTurn: lastTurn,
  );
}
