import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/i_match_event_visitor.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/match_paused.dart';
import 'package:domain/engine/events/match_resumed.dart';
import 'package:domain/engine/events/match_started.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/state_restored.dart';

import 'i_audio_facade.dart';
import 'music_track.dart';
import 'sound_cue.dart';

/// Plays the sounds of a match's own events, the same in every game.
///
/// Observer pattern: an observer of the session's match channel, which
/// `main` gives the use cases that create a match. Visitor pattern: it
/// reacts to each kind of match event through [IMatchEventVisitor], so it
/// asks no event its class. The screen picks the music; a match's start
/// and resume play it, and its pause pauses it. A move's own sounds come with its beats, from
/// the game's choreographer; an undo or a redo only clicks.
final class MatchSoundObserver
    implements IObserver<IMatchEvent>, IMatchEventVisitor {
  /// Creates the observer that plays its sounds on [_audio]; [_music] is
  /// its game's track, the one its match pauses and resumes.
  const MatchSoundObserver(this._audio, this._music);

  final IAudioFacade _audio;
  final MusicTrack _music;

  @override
  void onEvent(IMatchEvent event) => event.accept(this);

  @override
  void visitStarted(MatchStarted event) => _audio.resumeMusic(_music);

  @override
  void visitPaused(MatchPaused event) => _audio.pauseMusic(_music);

  @override
  void visitResumed(MatchResumed event) => _audio.resumeMusic(_music);

  @override
  void visitRejected(MoveRejected event) => _audio.play(SoundCue.rejected);

  @override
  void visitRestored(StateRestored event) => _audio.play(SoundCue.restore);

  @override
  void visitWon(MatchWon event) => _audio.afterBeats(SoundCue.victory);

  @override
  void visitLost(MatchLost event) => _audio.afterBeats(SoundCue.defeat);
}
