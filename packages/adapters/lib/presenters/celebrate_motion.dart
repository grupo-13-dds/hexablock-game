import 'cell_key.dart';
import 'i_board_motion.dart';
import 'i_motion_player.dart';

/// A milestone celebrated over one cell: [word] shown above [cell], with
/// the board left as it is. Merge's target tile is one (MRG-08).
///
/// Visitor pattern: a concrete element of `IBoardMotion`.
final class CelebrateMotion implements IBoardMotion {
  /// Creates the motion that shows [word] over [cell].
  const CelebrateMotion(this.cell, this.word);

  /// The cell the milestone happened on.
  final CellKey cell;

  /// What the screen shows, such as "2048!".
  final String word;

  @override
  Future<void> playOn(IMotionPlayer player) => player.celebrate(cell, word);
}
