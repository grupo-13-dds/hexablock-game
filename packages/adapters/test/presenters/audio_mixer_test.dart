import 'package:adapters/presenters/audio_mixer.dart';
import 'package:adapters/presenters/i_sound_output.dart';
import 'package:adapters/presenters/music_track.dart';
import 'package:adapters/presenters/sound_cue.dart';
import 'package:test/test.dart';

const _menu = MusicTrack('menu');
const _lines = MusicTrack('lines');

void main() {
  group('AudioMixer', () {
    test('should_play_held_jingles_only_when_the_beats_are_over', () {
      // Rule: PAT-08.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output)..afterBeats(SoundCue.victory);

      // Act
      mixer
        ..play(_place)
        ..beatsOver()
        ..beatsOver();

      // Assert
      expect(output.log, ['place', 'victory']);
    });

    test('should_switch_the_music_only_when_the_track_changes', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output);

      // Act
      mixer
        ..playMusic(_menu)
        ..playMusic(_menu)
        ..playMusic(_lines);

      // Assert
      expect(output.log, ['music menu', 'music lines']);
    });

    test('should_play_nothing_on_the_device_when_both_are_muted', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output, musicMuted: true, soundsMuted: true);

      // Act
      mixer
        ..playMusic(_menu)
        ..play(_place)
        ..afterBeats(SoundCue.defeat)
        ..beatsOver();

      // Assert
      expect(output.log, isEmpty);
    });

    test('should_start_the_screen_track_again_when_unmuted', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output, musicMuted: true)..playMusic(_lines);

      // Act
      mixer.unmuteMusic();

      // Assert
      expect(output.log, ['music lines']);
    });

    test('should_lower_the_music_to_a_third_when_its_match_pauses', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output)..playMusic(_lines);

      // Act
      mixer.lowerMusic(_lines);

      // Assert
      expect(output.log, ['music lines', 'volume 0.33']);
    });

    test(
      'should_play_the_next_track_at_full_volume_when_the_last_was_lowered',
      () {
        // Rule: APP-10.
        // Arrange: a paused match is left for the menu.
        final output = _FakeSoundOutput();
        final mixer = AudioMixer(output)
          ..playMusic(_lines)
          ..lowerMusic(_lines);
        output.log.clear();

        // Act
        mixer.playMusic(_menu);

        // Assert
        expect(output.log, ['volume 1.00', 'music menu']);
      },
    );

    test('should_play_the_music_lowered_when_unmuted_during_a_pause', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output)
        ..playMusic(_lines)
        ..muteMusic()
        ..lowerMusic(_lines);
      output.log.clear();

      // Act
      mixer.unmuteMusic();

      // Assert
      expect(output.log, ['music lines']);
    });

    test('should_ignore_a_pause_of_another_track_when_the_menu_plays', () {
      // Rule: APP-10.
      // Arrange: a match left for the menu announces its pause late.
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output)
        ..playMusic(_lines)
        ..playMusic(_menu);
      output.log.clear();

      // Act
      mixer.lowerMusic(_lines);

      // Assert
      expect(output.log, isEmpty);
    });

    test(
      'should_start_a_track_lowered_when_it_was_lowered_before_it_played',
      () {
        // Rule: APP-10.
        // Arrange: a match reopens paused before its music starts.
        final output = _FakeSoundOutput();
        final mixer = AudioMixer(output)
          ..playMusic(_menu)
          ..lowerMusic(_lines);
        output.log.clear();

        // Act
        mixer.playMusic(_lines);

        // Assert
        expect(output.log, ['volume 0.33', 'music lines']);
      },
    );

    test('should_pause_the_music_when_the_music_is_muted', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output)..playMusic(_menu);

      // Act
      mixer.muteMusic();

      // Assert
      expect(output.log, ['music menu', 'pause']);
    });

    test('should_play_the_music_but_no_sound_when_the_sounds_are_muted', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output)..muteSounds();

      // Act
      mixer
        ..playMusic(_menu)
        ..play(_place);

      // Assert
      expect(output.log, ['music menu']);
    });
  });
}

/// Writes each request it gets as words.
final class _FakeSoundOutput implements ISoundOutput {
  final List<String> log = [];

  @override
  void playSound(SoundCue cue) => log.add(cue.name);

  @override
  void playMusic(MusicTrack track) => log.add('music ${track.name}');

  @override
  void setMusicVolume(double volume) =>
      log.add('volume ${volume.toStringAsFixed(2)}');

  @override
  void pauseMusic() => log.add('pause');
}

/// A game's cue, as a choreographer declares one.
const _place = SoundCue('place');
