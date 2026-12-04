import 'cell_fill.dart';
import 'i_board_motion.dart';
import 'i_motion_player.dart';

/// Cells filled, each growing from its center: a placed piece, a new tile.
///
/// Visitor pattern: a concrete element of `IBoardMotion`.
final class AppearMotion implements IBoardMotion {
  /// Creates the motion over [cells].
  AppearMotion(List<CellFill> cells) : cells = List.unmodifiable(cells);

  /// What the motion animates.
  final List<CellFill> cells;

  @override
  Future<void> playOn(IMotionPlayer player) => player.appear(cells);
}
