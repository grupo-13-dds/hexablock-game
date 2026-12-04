import 'cell_key.dart';
import 'i_board_motion.dart';
import 'i_motion_player.dart';

/// Cells emptied: cleared lines.
///
/// Visitor pattern: a concrete element of `IBoardMotion`.
final class VanishMotion implements IBoardMotion {
  /// Creates the motion over [cells].
  VanishMotion(List<CellKey> cells) : cells = List.unmodifiable(cells);

  /// What the motion animates.
  final List<CellKey> cells;

  @override
  Future<void> playOn(IMotionPlayer player) => player.vanish(cells);
}
