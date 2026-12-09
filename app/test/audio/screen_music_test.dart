import 'package:adapters/presenters/i_audio_facade.dart';
import 'package:adapters/presenters/music_track.dart';
import 'package:adapters/presenters/sound_cue.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/audio/screen_music.dart';

void main() {
  group('ScreenMusic', () {
    testWidgets('should_play_each_screen_track_when_it_is_shown_again', (
      tester,
    ) async {
      // Rule: APP-10.
      // Arrange
      final audio = _FakeMusicAudio();
      final music = ScreenMusic(audio);
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [music.routes],
          home: music.play(
            const MusicTrack('menu'),
            Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => music.play(
                      const MusicTrack('lines'),
                      const Text('game'),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      // Act: open the game, then come back to the menu.
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      // Assert
      expect(audio.tracks, ['menu', 'lines', 'menu']);
    });
  });
}

/// Records each track it is asked to play, and plays nothing.
final class _FakeMusicAudio implements IAudioFacade {
  final List<String> tracks = [];

  @override
  void playMusic(MusicTrack track) => tracks.add(track.name);

  @override
  void play(SoundCue cue) {}

  @override
  void afterBeats(SoundCue cue) {}

  @override
  void beatsOver() {}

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
