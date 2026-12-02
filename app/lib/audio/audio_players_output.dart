import 'package:adapters/presenters/i_sound_output.dart';
import 'package:adapters/presenters/music_track.dart';
import 'package:adapters/presenters/sound_cue.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

/// Plays the app's sounds on the device with the `audioplayers` package.
///
/// The frameworks layer's [ISoundOutput]: each sound cue plays the file of
/// the same name in `assets/audio/sfx/`, and a music track loops the file
/// of its name in `assets/audio/music/`, so a new sound or track needs a
/// file and no code. Short sounds use one low-latency player per cue, so a
/// cue can play over the others and over the music. When the app goes to
/// the background the music stops, and it plays on when the app comes back
/// if it was playing and nothing paused it meanwhile (leaving a match
/// pauses it, and the mixer decides when it plays again). A sound that
/// fails to play is skipped: a missing sound never stops a match. It lives
/// as long as the app.
final class AudioPlayersOutput implements ISoundOutput {
  /// Creates the output and starts listening to the app's lifecycle.
  AudioPlayersOutput() {
    AppLifecycleListener(onHide: _hide, onShow: _show);
  }

  final AudioPlayer _music = AudioPlayer()..setReleaseMode(ReleaseMode.loop);
  final Map<SoundCue, AudioPlayer> _sounds = {};
  bool _playingWhenHidden = false;
  bool _pausedSinceHidden = false;

  @override
  void playSound(SoundCue cue) => _sounds
      .putIfAbsent(
        cue,
        () => AudioPlayer()..setPlayerMode(PlayerMode.lowLatency),
      )
      .play(AssetSource('audio/sfx/${cue.name}.wav'))
      .ignore();

  @override
  void playMusic(MusicTrack track) =>
      _music.play(AssetSource('audio/music/${track.name}.wav')).ignore();

  @override
  void pauseMusic() {
    _pausedSinceHidden = true;
    _music.pause().ignore();
  }

  @override
  void resumeMusic() => _music.resume().ignore();

  void _hide() {
    _playingWhenHidden = _music.state == PlayerState.playing;
    _pausedSinceHidden = false;
    _music.pause().ignore();
  }

  void _show() {
    if (_playingWhenHidden && !_pausedSinceHidden) resumeMusic();
  }
}
