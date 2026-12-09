import 'music_track.dart';
import 'sound_cue.dart';

/// Everything the app asks of the sound: short sounds, music and muting
/// each of them.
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

  /// Lowers the music to a third of its volume when [track] is the one
  /// playing, as a paused match does (APP-10): a match lowers only its own
  /// game's music, so a pause heard after its screen was left never quiets
  /// the menu's. When [track] is not playing, it starts lowered the next
  /// time it plays, unless it is raised first: a match that reopens paused
  /// never starts its music at full volume.
  void lowerMusic(MusicTrack track);

  /// Plays the music at full volume again when [track] is the one lowered,
  /// and forgets a lowering asked for [track] before it played.
  void raiseMusic(MusicTrack track);

  /// Silences the music until [unmuteMusic]; the sounds still play.
  void muteMusic();

  /// Lets the music play again: the screen's track starts.
  void unmuteMusic();

  /// Silences the short sounds until [unmuteSounds]; the music still
  /// plays.
  void muteSounds();

  /// Lets the short sounds play again.
  void unmuteSounds();
}
