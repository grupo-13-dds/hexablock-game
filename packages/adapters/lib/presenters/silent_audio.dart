import 'i_audio_facade.dart';
import 'music_track.dart';
import 'sound_cue.dart';

/// Audio that plays nothing.
///
/// Null Object pattern: the tests, and any build without sounds, pass it,
/// so no presenter or observer checks whether there is audio.
final class SilentAudio implements IAudioFacade {
  /// Creates the silent audio.
  const SilentAudio();

  @override
  void play(SoundCue cue) {}

  @override
  void afterBeats(SoundCue cue) {}

  @override
  void beatsOver() {}

  @override
  void playMusic(MusicTrack track) {}

  @override
  void lowerMusic(MusicTrack track) {}

  @override
  void raiseMusic(MusicTrack track) {}

  @override
  void muteMusic() {}

  @override
  void unmuteMusic() {}

  @override
  void muteSounds() {}

  @override
  void unmuteSounds() {}
}
