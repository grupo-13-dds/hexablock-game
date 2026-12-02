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
        ..play(SoundCue.place)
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

    test('should_send_nothing_to_the_device_when_muted', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output, muted: true);

      // Act
      mixer
        ..playMusic(_menu)
        ..play(SoundCue.place)
        ..afterBeats(SoundCue.defeat)
        ..beatsOver()
        ..resumeMusic(_menu);

      // Assert
      expect(output.log, isEmpty);
    });

    test('should_start_the_screen_track_again_when_unmuted', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output, muted: true)..playMusic(_lines);

      // Act
      mixer.unmute();

      // Assert
      expect(output.log, ['music lines']);
    });

    test('should_keep_the_music_paused_when_unmuted_during_a_pause', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output)
        ..playMusic(_lines)
        ..pauseMusic(_lines)
        ..mute();
      output.log.clear();

      // Act
      mixer.unmute();

      // Assert
      expect(output.log, isEmpty);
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
      mixer.pauseMusic(_lines);

      // Assert
      expect(output.log, isEmpty);
    });

    test('should_pause_the_music_when_muted', () {
      // Rule: APP-10.
      // Arrange
      final output = _FakeSoundOutput();
      final mixer = AudioMixer(output)..playMusic(_menu);

      // Act
      mixer.mute();

      // Assert
      expect(output.log, ['music menu', 'pause']);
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
  void pauseMusic() => log.add('pause');

  @override
  void resumeMusic() => log.add('resume');
}
