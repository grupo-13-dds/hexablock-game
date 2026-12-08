import 'i_motion_player.dart';

/// One animation on the board, naming the view model's cells by their keys.
///
/// Visitor pattern: the element; [playOn] calls the [IMotionPlayer] method
/// for its own kind, so a screen plays any motion without asking its class
/// (AGENTS.md rule 7).
abstract interface class IBoardMotion {
  /// Plays this motion on [player]; completes when it is over.
  Future<void> playOn(IMotionPlayer player);
}
