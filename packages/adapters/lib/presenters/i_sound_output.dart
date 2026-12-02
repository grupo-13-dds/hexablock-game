import 'music_track.dart';
import 'sound_cue.dart';

/// What plays sound on the device: short sounds and one looping track.
///
/// The port `AudioMixer` speaks to; the frameworks layer implements it with
/// an audio package, so the adapters name no package and no file. It only
/// plays: what to play, when, and whether the sound is muted is the
/// mixer's.
abstract interface class ISoundOutput {
  /// Plays [cue] once, over whatever plays.
  void playSound(SoundCue cue);

  /// Plays [track] in a loop from its start, in place of the music playing.
  void playMusic(MusicTrack track);

  /// Pauses the music.
  void pauseMusic();

  /// Resumes the paused music.
  void resumeMusic();
}
