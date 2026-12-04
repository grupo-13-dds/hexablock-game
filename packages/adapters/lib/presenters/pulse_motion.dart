import 'cell_key.dart';
import 'i_board_motion.dart';
import 'i_motion_player.dart';

/// Cells marked with a short pulse: merged tiles.
///
/// Visitor pattern: a concrete element of `IBoardMotion`.
final class PulseMotion implements IBoardMotion {
  /// Creates the motion over [cells].
  PulseMotion(List<CellKey> cells) : cells = List.unmodifiable(cells);

  /// What the motion animates.
  final List<CellKey> cells;

  @override
  Future<void> playOn(IMotionPlayer player) => player.pulse(cells);
}
