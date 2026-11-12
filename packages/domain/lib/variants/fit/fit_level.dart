import '../../shared/level_id.dart';
import '../../shared/piece.dart';
import 'piece_id.dart';

/// One hand-designed Hexa Fit level: its figure, its pieces and the limits
/// that decide its stars (FIT-01).
///
/// Immutable data. Reading a level from a file belongs to the adapters; this
/// class only holds what was read.
final class FitLevel {
  /// Creates the level; [pieces] is copied.
  ///
  /// [layout] is the figure in the format of `FixedBoardBuilder`: `.` for a
  /// cell of the figure and `-` for a hole. The first move limit is
  /// [minimumMoves], at least one move per piece; the second limits must not
  /// be below the first ones.
  FitLevel({
    required this.id,
    required this.layout,
    required List<Piece<PieceId>> pieces,
    required this.minimumMoves,
    required this.secondMoveLimit,
    required this.firstTimeLimit,
    required this.secondTimeLimit,
  }) : pieces = List.unmodifiable(pieces) {
    if (pieces.isEmpty) {
      throw ArgumentError.value(pieces, 'pieces', 'must not be empty');
    }
    // Every piece takes one placement, so no level is solved in fewer moves
    // than it has pieces (FIT-02).
    if (minimumMoves < pieces.length) {
      throw ArgumentError.value(
        minimumMoves,
        'minimumMoves',
        'must be at least the number of pieces (${pieces.length})',
      );
    }
    if (secondMoveLimit < minimumMoves) {
      throw ArgumentError.value(
        secondMoveLimit,
        'secondMoveLimit',
        'must not be below minimumMoves',
      );
    }
    if (secondTimeLimit < firstTimeLimit) {
      throw ArgumentError.value(
        secondTimeLimit,
        'secondTimeLimit',
        'must not be below firstTimeLimit',
      );
    }
  }

  /// The level's identifier, recorded with its stars: the same [LevelId] a
  /// finished play of this level reports in its result.
  final LevelId id;

  /// The figure to fill.
  final String layout;

  /// The pieces, in the order they are offered (FIT-03).
  final List<Piece<PieceId>> pieces;

  /// The fewest moves that solve the level; going over it loses one star.
  final int minimumMoves;

  /// Going over this many moves loses two stars.
  final int secondMoveLimit;

  /// Taking longer than this loses one star.
  final Duration firstTimeLimit;

  /// Taking longer than this loses two stars.
  final Duration secondTimeLimit;

  /// The stars lost to [moves] (FIT-13): 0, 1 or 2.
  int starsLostToMoves(int moves) {
    if (moves > secondMoveLimit) return 2;
    if (moves > minimumMoves) return 1;
    return 0;
  }

  /// The stars lost to the playing time [elapsed] (FIT-13): 0, 1 or 2.
  int starsLostToTime(Duration elapsed) {
    if (elapsed > secondTimeLimit) return 2;
    if (elapsed > firstTimeLimit) return 1;
    return 0;
  }
}
