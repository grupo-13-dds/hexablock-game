import 'cell_transfer.dart';
import 'i_board_motion.dart';
import 'i_motion_player.dart';

/// What some cells hold moving to others: sliding tiles.
///
/// Visitor pattern: a concrete element of `IBoardMotion`.
final class MoveMotion implements IBoardMotion {
  /// Creates the motion over [transfers].
  MoveMotion(List<CellTransfer> transfers)
    : transfers = List.unmodifiable(transfers);

  /// What the motion animates.
  final List<CellTransfer> transfers;

  @override
  Future<void> playOn(IMotionPlayer player) => player.move(transfers);
}
