import 'i_board_motion.dart';
import 'i_motion_player.dart';

/// No animation: a beat that is only a sound, such as a new tray dealt.
///
/// Null Object pattern: it plays nothing and completes at once, so a beat
/// always has a motion and nobody checks for a missing one.
final class NoMotion implements IBoardMotion {
  /// Creates the motion that does nothing.
  const NoMotion();

  @override
  Future<void> playOn(IMotionPlayer player) => Future<void>.value();
}
