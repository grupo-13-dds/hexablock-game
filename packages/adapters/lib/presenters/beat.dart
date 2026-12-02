import 'i_board_motion.dart';
import 'sound_cue.dart';

/// One step of what a move did, as the screen shows it: a [sound] and the
/// [motion] that goes with it.
///
/// A move gives its beats in order (`IBeatSource`); `MatchPresenter` starts
/// each beat's sound and waits for its motion before the next.
final class Beat {
  /// Creates the step that plays [sound] and animates [motion].
  const Beat(this.motion, this.sound);

  /// The animation on the board.
  final IBoardMotion motion;

  /// The sound that marks it.
  final SoundCue sound;
}
