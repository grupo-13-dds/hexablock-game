import 'dart:async';

import 'package:application/i_use_case.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/action_result.dart';

import '../mappers/i_input_mapper.dart';
import '../mappers/i_view_model_mapper.dart';
import 'i_audio_facade.dart';
import 'music_track.dart';
import 'i_beat_source.dart';
import 'i_match_controls.dart';
import 'i_match_presenter.dart';
import 'i_match_view.dart';

/// Runs one match of any game for its screen: plays the player's inputs,
/// pauses and resumes, applies the actions its game alone offers (undo and
/// redo), and shows a new view model after each change.
///
/// Every action goes through an application use case (AGENTS.md, rule 9),
/// and the presenter holds no domain session: the use cases find the match
/// through their active-match slot, and the presenter learns what to draw
/// by reading the match (`ReadMatchUseCase`); its clock reads only the
/// playing time (`ReadElapsedTimeUseCase`), so a tick copies no state. Saving the progress when a
/// match ends is the application's policy, so it belongs to the use cases
/// `main` gives it (`SaveProgressOnMatchEndUseCase`), not to the presenter. The two
/// parts that differ per game come from the mappers `main` gives it: the
/// [IInputMapper] turns the screen's input into the game's move, and the
/// [IViewModelMapper] turns the match into the view model. So one class
/// presents Lines, Merge and Fit, and the screen, which holds it as its
/// [IMatchControls], names no domain type. The controls built on it hold
/// it as its [IMatchPresenter].
///
/// After each change it shows what happened step by step: it takes the
/// beats of the change from the game's choreographer ([IBeatSource]),
/// starts each beat's sound on the [IAudioFacade] and waits for the
/// screen to play its motion, then shows the new view model and tells the
/// audio the beats are over. While a move, an undo, a redo or a restart is
/// being shown, another of them is ignored: a tap cannot start a move on a
/// board the screen has not finished drawing. A pause is never ignored,
/// so leaving the app always pauses the match.
///
/// What it asks of the match (a move, an undo or a redo, a restart's deal,
/// a pause, a resume) runs one request at a time, in the order asked, so
/// none acts on a match another is still changing; only those requests
/// wait their turn, never a motion, so a pause acts at once even while a
/// move is being shown. A pause or a resume reads the phase and acts in
/// the same turn, and only a match being played is paused (only a paused
/// one resumed, or a won one its game lets the player keep playing): one
/// already over would refuse it, and a refusal sounds like a refused move. The match is then shown paused or playing once the
/// change being shown is over, so its motions and its end screen play out
/// first. A pause asked during a restart (a screen asks one when it is
/// left while a match being played is dealt again) waits for the deal, so
/// it pauses the new match, or the old one if the deal fails.
///
/// What only some games can do (undo and redo) reaches it as a use case of
/// the active match, through [apply], which `UndoControls` calls. `main`
/// builds those use cases over the game's slot, and the undo use cases
/// accept only a slot that can undo, so an undo for Merge's match compiles
/// and the same undo for Lines' does not (§3.2), with no type check
/// (AGENTS.md, rule 7).
final class MatchPresenter<TInput, TMove extends Object, TState, TViewModel>
    implements IMatchPresenter<TInput> {
  MatchPresenter._(
    this._restart,
    this._play,
    this._pause,
    this._resume,
    this._read,
    this._elapsed,
    this._inputMapper,
    this._mapper,
    this._view,
    this._beats,
    this._audio,
    this._music,
  );

  /// Opens a match with [open], shows it on [view], and gives back the
  /// presenter that runs it.
  ///
  /// [open] and [restart] run the game's use cases with their input
  /// already chosen in `main`. [open] brings the match the screen shows
  /// first: for Lines and Merge the kept match, or a new one dealt from a
  /// seed when none is kept (`OpenGameUseCase`); for Fit the level
  /// (`StartLevelUseCase`). [restart] deals a new match for "new game" and
  /// "retry" ([restart] on the presenter): a new seed for Lines and Merge,
  /// which also replaces the kept match, and the same level for Fit. They
  /// are two actions because reopening the kept match would bring back a
  /// lost match the player asked to retry. So the presenter starts any kind
  /// of match without knowing what it starts from, and a new kind of start
  /// needs no change here.
  ///
  /// The other use cases are the ones the match needs, all over the same
  /// active match: [play], [pause], [resume], [read], which gives the
  /// match as it is now, and [elapsed], which gives only its playing time.
  /// [inputMapper] turns the screen's input into the
  /// move [play] is given; [mapper] turns the match into [view]'s view
  /// model. [beats] gives the steps of each change, the game's
  /// choreographer that `main` also gives the use cases creating the match,
  /// and [audio] plays their sounds.
  ///
  /// Throws [StateError], with the match's reason, when the match refuses
  /// the start; nothing is shown then. No game refuses a start today, and
  /// what a screen should do about one is not decided yet; a start never
  /// ends a match, so its result is read only for the refusal.
  static Future<MatchPresenter<TInput, TMove, TState, TViewModel>>
  start<TInput, TMove extends Object, TState, TViewModel>({
    required Future<ActionResult> Function() open,
    required Future<ActionResult> Function() restart,
    required IUseCase<TMove, ActionResult> play,
    required IUseCase<CurrentMatchRequest, ActionResult> pause,
    required IUseCase<CurrentMatchRequest, ActionResult> resume,
    required IUseCase<CurrentMatchRequest, MatchSnapshot<TState>> read,
    required IUseCase<CurrentMatchRequest, Duration> elapsed,
    required IInputMapper<TState, TInput, TMove> inputMapper,
    required IViewModelMapper<TState, TViewModel> mapper,
    required IMatchView<TViewModel> view,
    required IBeatSource beats,
    required IAudioFacade audio,
    required MusicTrack music,
  }) async {
    _refusalOf(await open());
    final presenter = MatchPresenter<TInput, TMove, TState, TViewModel>._(
      restart,
      play,
      pause,
      resume,
      read,
      elapsed,
      inputMapper,
      mapper,
      view,
      beats,
      audio,
      music,
    );
    await presenter._playMusic();
    await presenter._show();
    return presenter;
  }

  /// Plays the match's music once the match is open, before its opening
  /// beats, lowered or raised first by its phase. A match reopened paused
  /// announces nothing, so its music is lowered here, as a pause would, and
  /// never starts at full volume; a match that plays raises it, so a pause
  /// announced late by a match left earlier does not quiet this one. When
  /// the player closed the screen while the match was opening, the screen
  /// below keeps its music.
  Future<void> _playMusic() async {
    final match = await _read.execute(const CurrentMatchRequest());
    if (!_view.isOpen) return;
    if (match.phase == MatchPhase.paused) {
      _audio.lowerMusic(_music);
    } else {
      _audio.raiseMusic(_music);
    }
    _audio.playMusic(_music);
  }

  final Future<ActionResult> Function() _restart;
  final IUseCase<TMove, ActionResult> _play;
  final IUseCase<CurrentMatchRequest, ActionResult> _pause;
  final IUseCase<CurrentMatchRequest, ActionResult> _resume;
  final IUseCase<CurrentMatchRequest, MatchSnapshot<TState>> _read;
  final IUseCase<CurrentMatchRequest, Duration> _elapsed;
  final IInputMapper<TState, TInput, TMove> _inputMapper;
  final IViewModelMapper<TState, TViewModel> _mapper;
  final IMatchView<TViewModel> _view;
  final IBeatSource _beats;
  final IAudioFacade _audio;
  final MusicTrack _music;

  /// Whether a move, an undo, a redo or a restart is being shown.
  bool _busy = false;

  /// Completes once the change being shown, if any, is over.
  Future<void> _changeShown = Future<void>.value();

  /// Completes once the last request asked of the match has run.
  Future<void> _lastRequest = Future<void>.value();

  /// Plays the move [input] stands for in the match as it is now. When the
  /// match accepts it, shows its beats and the new view model; a refused
  /// move shows nothing new. Gives back whether the match accepted it; a
  /// move asked for while another change is being shown is ignored, and
  /// gives back false.
  @override
  Future<bool> play(TInput input) async {
    if (_busy) return false;
    final result = await _whileBusy(
      () => _showIfAccepted(
        _inTurn(() async {
          final match = await _read.execute(const CurrentMatchRequest());
          return _play.execute(_inputMapper.toMove(input, match.state));
        }),
      ),
    );
    return result.accepted;
  }

  /// Runs [action] on the active match, then, like [play], shows the new
  /// view model; a refused action shows nothing new. Gives back the match's
  /// answer.
  ///
  /// The way in for what only some games can do: `main` gives Merge's and
  /// Fit's `UndoControls` their undo and redo use cases, which run them
  /// here. It can only be given a use case, never the session itself.
  @override
  Future<ActionResult> apply(
    IUseCase<CurrentMatchRequest, ActionResult> action,
  ) async => _busy
      ? const ActionResult.rejected('a change is being shown')
      : _whileBusy(
          () => _showIfAccepted(
            _inTurn(() => action.execute(const CurrentMatchRequest())),
          ),
        );

  /// Pauses the match if it is being played, and shows it paused; the
  /// paused time is not counted.
  @override
  Future<void> pause() => _showIfDone(const {MatchPhase.playing}, _pause);

  /// Resumes the match if it is paused, or keeps playing it if it is won
  /// and the match lets the player go on (Merge, MRG-08), and shows it
  /// playing again.
  @override
  Future<void> resume() =>
      _showIfDone(const {MatchPhase.paused, MatchPhase.victory}, _resume);

  /// Deals a new match with the restart `main` gave and shows it. Gives
  /// back whether it did: a restart asked while another change is being
  /// shown is ignored.
  ///
  /// Throws [StateError], with the match's reason, when the new match
  /// refuses its start; nothing new is shown then.
  @override
  Future<bool> restart() async {
    if (_busy) return false;
    await _whileBusy(() async {
      _refusalOf(await _inTurn(_restart));
      await _show();
      return const ActionResult.accepted();
    });
    return true;
  }

  /// The match's playing time now, paused time excluded.
  ///
  /// A screen whose clock ticks between moves reads it once a second and
  /// redraws only its clock: nothing else changes between moves, so the
  /// match is neither read whole nor mapped and shown again for it.
  @override
  Future<Duration> elapsed() => _elapsed.execute(const CurrentMatchRequest());

  /// Throws [StateError] with the reason when [started] was refused.
  static void _refusalOf(ActionResult started) {
    if (!started.accepted) {
      throw StateError('the match refused the start: ${started.reason}');
    }
  }

  Future<ActionResult> _showIfAccepted(Future<ActionResult> action) async {
    final result = await action;
    if (!result.accepted) return result;
    await _show();
    return result;
  }

  /// Runs [request] in its turn if the match is in one of [phases], those
  /// that may accept it, and once the change being shown is over, shows the
  /// match as it is, without taking the beats: a move being shown keeps its
  /// own. The match is shown even when it was not in [phases], so a screen
  /// left showing an older phase (a restart whose motion failed) catches up.
  Future<void> _showIfDone(
    Set<MatchPhase> phases,
    IUseCase<CurrentMatchRequest, ActionResult> request,
  ) async {
    await _inTurn(() async {
      final now = await _read.execute(const CurrentMatchRequest());
      if (phases.contains(now.phase)) {
        await request.execute(const CurrentMatchRequest());
      }
    });
    MatchSnapshot<TState> match;
    // A change begun while the match was read is waited for too, since a
    // refused one shows nothing.
    do {
      await _changeShown;
      match = await _read.execute(const CurrentMatchRequest());
    } while (_busy);
    _view.show(_mapper.toViewModel(match));
  }

  /// Runs [request] once every request asked before it has run, and gives
  /// back its answer; one that fails does not stop the ones after it.
  Future<TAnswer> _inTurn<TAnswer>(Future<TAnswer> Function() request) {
    final answer = _lastRequest.then((_) => request());
    _lastRequest = answer.then<void>((_) {}, onError: (Object _) {});
    return answer;
  }

  /// Runs [change] as the one change being shown, so a board-changing
  /// request made meanwhile is ignored.
  Future<ActionResult> _whileBusy(
    Future<ActionResult> Function() change,
  ) async {
    final over = Completer<void>();
    _busy = true;
    _changeShown = over.future;
    try {
      return await change();
    } finally {
      _busy = false;
      over.complete();
    }
  }

  /// Plays the beats of what happened since the last show, each beat's
  /// sound with its motion, then shows the match as it is once they are
  /// over (a pause may have come meanwhile) and tells the audio the beats
  /// are over. It tells the audio even when a motion or the read fails,
  /// such as when the screen closes in the middle of a move, so a jingle
  /// held for the move never plays after a later one.
  Future<void> _show() async {
    try {
      for (final beat in _beats.takeBeats()) {
        _audio.play(beat.sound);
        await _view.play(beat.motion);
      }
      _view.show(
        _mapper.toViewModel(await _read.execute(const CurrentMatchRequest())),
      );
    } finally {
      _audio.beatsOver();
    }
  }
}
