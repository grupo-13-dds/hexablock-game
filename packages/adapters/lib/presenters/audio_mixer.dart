import 'package:domain/shared/optional.dart';

import 'i_audio_facade.dart';
import 'i_sound_output.dart';
import 'music_track.dart';
import 'sound_cue.dart';

/// The app's audio: decides what the device plays, and when.
///
/// Facade pattern: the implementation of [IAudioFacade] over the device's
/// [ISoundOutput]. It keeps the jingles a move holds back until its beats
/// are over, the track of the screen being shown, whether a paused match
/// lowered the music, and whether the player muted the sound (APP-10). A
/// muted mixer plays nothing on the device, though it still sets the
/// music's volume, so unmuting starts the screen's track again at the
/// volume it should have.
final class AudioMixer implements IAudioFacade {
  /// Creates the mixer playing on [_output], [muted] or not from the start.
  AudioMixer(this._output, {bool muted = false}) : _muted = muted;

  /// The music's volume while a paused match lowers it.
  static const double _loweredVolume = 1 / 3;

  final ISoundOutput _output;
  bool _muted;
  bool _lowered = false;
  Optional<MusicTrack> _track = const Optional.none();
  final List<SoundCue> _held = [];

  @override
  void play(SoundCue cue) {
    if (!_muted) _output.playSound(cue);
  }

  @override
  void afterBeats(SoundCue cue) => _held.add(cue);

  @override
  void beatsOver() {
    final held = List.of(_held);
    _held.clear();
    held.forEach(play);
  }

  @override
  void playMusic(MusicTrack track) {
    if (_plays(track)) return;
    _track = Optional.of(track);
    if (_lowered) _raise();
    if (!_muted) _output.playMusic(track);
  }

  @override
  void lowerMusic(MusicTrack track) {
    if (!_plays(track) || _lowered) return;
    _lowered = true;
    _output.setMusicVolume(_loweredVolume);
  }

  @override
  void raiseMusic(MusicTrack track) {
    if (_plays(track) && _lowered) _raise();
  }

  /// Plays the music at full volume again.
  void _raise() {
    _lowered = false;
    _output.setMusicVolume(1);
  }

  /// Whether [track] is the screen's track, at full volume or lowered.
  bool _plays(MusicTrack track) =>
      _track.fold(some: (current) => current == track, none: () => false);

  @override
  void mute() {
    _muted = true;
    _output.pauseMusic();
  }

  @override
  void unmute() {
    _muted = false;
    _track.fold(some: _output.playMusic, none: () {});
  }
}
