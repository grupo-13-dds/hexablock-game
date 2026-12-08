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
/// lowered the music, and whether the player muted the music or the
/// sounds, each on its own (APP-10). Muted music plays nothing on the
/// device, though the mixer still sets its volume, so unmuting starts the
/// screen's track again at the volume it should have.
final class AudioMixer implements IAudioFacade {
  /// Creates the mixer playing on [_output], its music [musicMuted] and its
  /// sounds [soundsMuted] or not from the start.
  AudioMixer(this._output, {bool musicMuted = false, bool soundsMuted = false})
    : _musicMuted = musicMuted,
      _soundsMuted = soundsMuted;

  /// The music's volume while a paused match lowers it.
  static const double _loweredVolume = 1 / 3;

  final ISoundOutput _output;
  bool _musicMuted;
  bool _soundsMuted;
  bool _lowered = false;
  Optional<MusicTrack> _track = const Optional.none();

  /// A track lowered before it started playing: it starts lowered.
  Optional<MusicTrack> _loweredBeforePlaying = const Optional.none();
  final List<SoundCue> _held = [];

  @override
  void play(SoundCue cue) {
    if (!_soundsMuted) _output.playSound(cue);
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
    final startsLowered = _isLoweredBeforePlaying(track);
    _loweredBeforePlaying = const Optional.none();
    if (startsLowered) {
      _lower();
    } else if (_lowered) {
      _raise();
    }
    if (!_musicMuted) _output.playMusic(track);
  }

  /// Lowers [track]'s music. A track not playing, such as the track of a
  /// match that reopens paused before its music starts, is remembered and
  /// starts lowered when it plays, unless it is raised first.
  @override
  void lowerMusic(MusicTrack track) {
    if (_plays(track)) {
      _lower();
    } else {
      _loweredBeforePlaying = Optional.of(track);
    }
  }

  /// Raises [track]'s music; a lowering remembered for it is forgotten.
  @override
  void raiseMusic(MusicTrack track) {
    if (_isLoweredBeforePlaying(track)) {
      _loweredBeforePlaying = const Optional.none();
    }
    if (_plays(track) && _lowered) _raise();
  }

  /// Plays the music at a third of its volume, unless it already is.
  void _lower() {
    if (_lowered) return;
    _lowered = true;
    _output.setMusicVolume(_loweredVolume);
  }

  /// Plays the music at full volume again.
  void _raise() {
    _lowered = false;
    _output.setMusicVolume(1);
  }

  /// Whether [track] was lowered before it started playing.
  bool _isLoweredBeforePlaying(MusicTrack track) => _loweredBeforePlaying.fold(
    some: (lowered) => lowered == track,
    none: () => false,
  );

  /// Whether [track] is the screen's track, at full volume or lowered.
  bool _plays(MusicTrack track) =>
      _track.fold(some: (current) => current == track, none: () => false);

  @override
  void muteMusic() {
    _musicMuted = true;
    _output.pauseMusic();
  }

  @override
  void unmuteMusic() {
    _musicMuted = false;
    _track.fold(some: _output.playMusic, none: () {});
  }

  @override
  void muteSounds() => _soundsMuted = true;

  @override
  void unmuteSounds() => _soundsMuted = false;
}
