import 'i_board_motion.dart';
import 'i_motion_player.dart';

/// Cells emptied: cleared lines.
///
/// Visitor pattern: a concrete element of `IBoardMotion`.
final class VanishMotion implements IBoardMotion {
  /// Creates the motion over [cells].
  VanishMotion(List<int> cells) : cells = List.unmodifiable(cells);

  /// What the motion animates.
  final List<int> cells;

  @override
  Future<void> playOn(IMotionPlayer player) => player.vanish(cells);
}
