import 'package:domain/shared/optional.dart';

import 'i_audio_facade.dart';
import 'i_sound_output.dart';
import 'music_track.dart';
import 'sound_cue.dart';

/// The app's audio: decides what the device plays, and when.
///
/// Facade pattern: the implementation of [IAudioFacade] over the device's
/// [ISoundOutput]. It keeps the jingles a move holds back until its beats
/// are over, the track of the screen being shown, whether the music is
/// paused, and whether the player muted the sound (APP-10); a muted mixer
/// sends nothing to the device, and unmuting starts the screen's track
/// again unless the music is paused.
final class AudioMixer implements IAudioFacade {
  /// Creates the mixer playing on [_output], [muted] or not from the start.
  AudioMixer(this._output, {bool muted = false}) : _muted = muted;

  final ISoundOutput _output;
  bool _muted;
  bool _paused = false;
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
    _paused = false;
    if (!_muted) _output.playMusic(track);
  }

  @override
  void pauseMusic(MusicTrack track) {
    if (!_plays(track)) return;
    _paused = true;
    _output.pauseMusic();
  }

  @override
  void resumeMusic(MusicTrack track) {
    if (!_plays(track)) return;
    _paused = false;
    if (!_muted) _output.resumeMusic();
  }

  /// Whether [track] is the screen's track, playing or paused.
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
    if (_paused) return;
    _track.fold(some: _output.playMusic, none: () {});
  }
}
