import 'cell_key.dart';
import 'i_board_motion.dart';
import 'i_motion_player.dart';

/// Cells emptied: cleared lines, and how many lines they made up.
///
/// Visitor pattern: a concrete element of `IBoardMotion`.
final class VanishMotion implements IBoardMotion {
  /// Creates the motion over [cells], which made up [lines] lines.
  VanishMotion(List<CellKey> cells, {this.lines = 1})
    : cells = List.unmodifiable(cells);

  /// What the motion animates.
  final List<CellKey> cells;

  /// How many lines the cells made up.
  final int lines;

  @override
  Future<void> playOn(IMotionPlayer player) => player.vanish(cells, lines);
}
