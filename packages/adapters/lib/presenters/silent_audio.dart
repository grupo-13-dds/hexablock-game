import 'i_audio_facade.dart';
import 'sound_cue.dart';

/// Audio that plays nothing.
///
/// Null Object pattern: `main` passes it until the app has sounds, so no
/// presenter or observer checks whether there is audio.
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
  void startMusic() {}

  @override
  void pauseMusic() {}

  @override
  void resumeMusic() {}
}
