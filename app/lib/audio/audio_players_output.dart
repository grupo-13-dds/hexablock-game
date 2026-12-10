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
/// cue can play over the others and over the music; they mix in without
/// taking the device's audio focus, because on Android a player that takes
/// the focus makes the music's player lose it and stop for good. The music's requests
/// run one after another, each once the one before it is done or a few
/// seconds have passed, so a pause or a volume change never lands while a
/// track is still loading and a request that never ends blocks nothing.
/// Whether the music should be playing is kept as asked, not read from the
/// player, which may still be working through the queue. When the
/// app goes to the background the music stops, and it plays on when the
/// app comes back if it was playing and nothing paused it meanwhile
/// (muting pauses it, and the mixer decides when it plays again). A sound
/// that fails to play is skipped: a missing sound never stops a match. No
/// player reports its position: the package asks for it on every frame
/// while a player plays, which kept every screen redrawing 120 times a
/// second, and the app never shows a position. It lives as long as the
/// app.
final class AudioPlayersOutput implements ISoundOutput {
  /// Creates the output and starts listening to the app's lifecycle.
  AudioPlayersOutput() {
    AppLifecycleListener(onHide: _hide, onShow: _show);
  }

  final AudioPlayer _music = AudioPlayer()
    ..positionUpdater = null
    ..setReleaseMode(ReleaseMode.loop);
  final Map<SoundCue, AudioPlayer> _sounds = {};
  Future<void> _musicDone = Future.value();
  bool _musicOn = false;
  bool _playingWhenHidden = false;
  bool _pausedSinceHidden = false;

  /// Plays [cue] from its start. Its player is stopped first: a
  /// low-latency player still marked playing ignores another play, so a
  /// cue heard twice in quick succession, such as two merges, would be
  /// silent the second time.
  @override
  void playSound(SoundCue cue) {
    final player = _sounds.putIfAbsent(
      cue,
      () => AudioPlayer()
        ..positionUpdater = null
        ..setPlayerMode(PlayerMode.lowLatency)
        ..setAudioContext(_mixedIn),
    );
    player
        .stop()
        .then((_) => player.play(AssetSource('audio/sfx/${cue.name}.wav')))
        .ignore();
  }

  /// How a short sound plays: mixed in, leaving the audio focus to the
  /// music.
  static final AudioContext _mixedIn = AudioContextConfig(
    focus: AudioContextConfigFocus.mixWithOthers,
  ).build();

  /// How long a music request may take before the next one runs anyway.
  static const Duration _requestLimit = Duration(seconds: 5);

  @override
  void playMusic(MusicTrack track) {
    _musicOn = true;
    _afterMusicDone(
      () => _music.play(AssetSource('audio/music/${track.name}.ogg')),
    );
  }

  @override
  void setMusicVolume(double volume) =>
      _afterMusicDone(() => _music.setVolume(volume));

  @override
  void pauseMusic() {
    _musicOn = false;
    _pausedSinceHidden = true;
    _afterMusicDone(_music.pause);
  }

  /// Runs [request] once the music's earlier requests are done; a request
  /// that fails, or takes longer than [_requestLimit], is left behind and
  /// the next one runs.
  void _afterMusicDone(Future<void> Function() request) {
    _musicDone = _musicDone
        .then((_) => request().timeout(_requestLimit))
        .catchError((Object _) {});
  }

  void _hide() {
    _playingWhenHidden = _musicOn;
    _pausedSinceHidden = false;
    _afterMusicDone(_music.pause);
  }

  void _show() {
    if (_playingWhenHidden && !_pausedSinceHidden) {
      _afterMusicDone(_music.resume);
    }
  }
}
