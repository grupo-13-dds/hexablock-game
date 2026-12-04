import 'music_track.dart';
import 'sound_cue.dart';

/// Everything the app asks of the sound: short sounds, music and mute.
///
/// Facade pattern: one small interface in front of the audio (PAT-08). Its
/// implementation is `AudioMixer`, over the device's `ISoundOutput`; the
/// tests and a build without sounds use the Null Object [SilentAudio].
abstract interface class IAudioFacade {
  /// Plays [cue] now.
  void play(SoundCue cue);

  /// Plays [cue] once the beats of the move being shown are over, such as
  /// the jingle of a won match after its last move's steps.
  void afterBeats(SoundCue cue);

  /// Says the beats of the move being shown are over: plays what
  /// [afterBeats] kept.
  void beatsOver();

  /// Plays [track], the music of the screen being shown, in place of the
  /// music playing; the same track only goes on.
  void playMusic(MusicTrack track);

  /// Pauses the music when [track] is the one playing: a match pauses only
  /// its own game's music, so a pause heard after its screen was left never
  /// stops the menu's.
  void pauseMusic(MusicTrack track);

  /// Resumes the music when [track] is the one paused.
  void resumeMusic(MusicTrack track);

  /// Silences every sound and the music until [unmute].
  void mute();

  /// Lets the sounds and the music play again.
  void unmute();
}
