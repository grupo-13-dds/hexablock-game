import 'sound_cue.dart';

/// Everything the match asks of the sound: short sounds and music.
///
/// Facade pattern: one small interface in front of the audio, which the
/// frameworks layer implements (PAT-08); the adapters name no package and
/// no file. Until the sounds exist, `main` passes [SilentAudio].
abstract interface class IAudioFacade {
  /// Plays [cue] now.
  void play(SoundCue cue);

  /// Plays [cue] once the beats of the move being shown are over, such as
  /// the jingle of a won match after its last move's steps.
  void afterBeats(SoundCue cue);

  /// Says the beats of the move being shown are over: plays what
  /// [afterBeats] kept.
  void beatsOver();

  /// Starts the music of a match.
  void startMusic();

  /// Pauses the music.
  void pauseMusic();

  /// Resumes the paused music.
  void resumeMusic();
}
