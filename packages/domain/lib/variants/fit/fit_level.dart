import '../../engine/level_id.dart';
import '../../geometry/i_coord.dart';
import '../../shared/piece.dart';
import 'piece_id.dart';
import 'star_brackets.dart';

/// One hand-designed Hexa Fit level: its figure, its pieces and the brackets
/// that decide its stars (FIT-01).
///
/// Immutable data. Reading a level from a file belongs to the adapters; this
/// class only holds what was read.
final class FitLevel {
  /// Creates the level; [figure] and [pieces] are copied.
  ///
  /// [figure] is every cell to fill, as the grid's own cells. The
  /// [brackets]' minimum moves must be at least one move per piece.
  FitLevel({
    required this.id,
    required List<ICoord> figure,
    required List<Piece<PieceId>> pieces,
    required this.brackets,
  }) : figure = List.unmodifiable(figure),
       pieces = List.unmodifiable(pieces) {
    if (pieces.isEmpty) {
      throw ArgumentError.value(pieces, 'pieces', 'must not be empty');
    }
    // Every piece takes one placement, so no level is solved in fewer moves
    // than it has pieces (FIT-02).
    if (brackets.minimumMoves < pieces.length) {
      throw ArgumentError.value(
        brackets.minimumMoves,
        'minimumMoves',
        'must be at least the number of pieces (${pieces.length})',
      );
    }
  }

  /// The level's identifier, recorded with its stars: the same [LevelId] a
  /// finished play of this level reports in its result.
  final LevelId id;

  /// The figure to fill: every cell of it.
  final List<ICoord> figure;

  /// The pieces, in the order they are offered (FIT-03).
  final List<Piece<PieceId>> pieces;

  /// The moves and the time that keep each star (FIT-13).
  final StarBrackets brackets;
}
