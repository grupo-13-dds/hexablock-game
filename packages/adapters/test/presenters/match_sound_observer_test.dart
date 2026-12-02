import 'package:adapters/presenters/i_audio_facade.dart';
import 'package:adapters/presenters/match_sound_observer.dart';
import 'package:adapters/presenters/sound_cue.dart';
import 'package:domain/engine/events/match_paused.dart';
import 'package:domain/engine/events/match_resumed.dart';
import 'package:domain/engine/events/match_started.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:test/test.dart';

/// Writes each audio request as words.
final class _FakeAudio implements IAudioFacade {
  final List<String> log = [];

  @override
  void play(SoundCue cue) => log.add(cue.name);

  @override
  void afterBeats(SoundCue cue) => log.add('after ${cue.name}');

  @override
  void beatsOver() => log.add('beatsOver');

  @override
  void startMusic() => log.add('start music');

  @override
  void pauseMusic() => log.add('pause music');

  @override
  void resumeMusic() => log.add('resume music');
}

void main() {
  group('MatchSoundObserver', () {
    test('should_play_the_sound_of_each_match_event_when_heard', () {
      // Rule: PAT-10.
      // Arrange
      final audio = _FakeAudio();
      final observer = MatchSoundObserver(audio);

      // Act
      observer
        ..onEvent(const MatchStarted())
        ..onEvent(const MatchPaused())
        ..onEvent(const MatchResumed())
        ..onEvent(const MoveRejected('no room'))
        ..onEvent(const StateRestored(wasUndo: true));

      // Assert
      expect(audio.log, [
        'start music',
        'pause music',
        'resume music',
        'rejected',
        'restore',
      ]);
    });
  });
}
