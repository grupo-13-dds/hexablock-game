import 'package:application/i_use_case.dart';
import 'package:application/use_cases/current_match.dart';
import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/engine/action_result.dart';

import '../mappers/i_view_model_mapper.dart';
import 'i_match_view.dart';

/// Runs one match of any game for its screen: plays moves, pauses and
/// resumes, applies the actions its game alone offers (undo and redo), and
/// shows a new view model after each change.
///
/// Every action goes through an application use case (AGENTS.md, rule 9),
/// and the presenter holds no domain session: the use cases find the match
/// through their active-match slot, and the presenter learns what to draw
/// by reading the match (`ReadMatchUseCase`). Saving the progress when a
/// match ends is the application's policy, so it belongs to the use cases
/// `main` gives it (`ProgressSavingUseCase`), not to the presenter. The one
/// part that differs per game, the view model, comes from the
/// [IViewModelMapper] `main` gives it, so one class presents Lines, Merge
/// and Fit.
///
/// What only some games can do (undo and redo) reaches it as a use case of
/// the active match, through [apply]. `main` builds those use cases over the
/// game's slot, and the undo use cases accept only a slot that can undo, so
/// an undo for Merge's match compiles and the same undo for Lines' does not
/// (§3.2), with no type check (AGENTS.md, rule 7).
final class MatchPresenter<TMove extends Object, TState, TViewModel> {
  MatchPresenter._(
    this._play,
    this._pause,
    this._resume,
    this._read,
    this._mapper,
    this._view,
  );

  /// Starts a match with [startGame], shows it on [view], and gives back
  /// the presenter that runs it.
  ///
  /// [startGame] runs the game's start use case with its input already
  /// chosen in `main`: a seed for Lines and Merge (`StartGameUseCase`), a
  /// level for Fit (`StartLevelUseCase`). So the presenter starts any kind
  /// of match without knowing what it starts from, and a new kind of start
  /// needs no change here.
  ///
  /// The other use cases are the ones the match needs, all over the same
  /// active match: [play], [pause], [resume], and [read], which gives the
  /// match as it is now. [mapper] turns that into [view]'s view model.
  static Future<MatchPresenter<TMove, TState, TViewModel>>
  start<TMove extends Object, TState, TViewModel>({
    required Future<ActionResult> Function() startGame,
    required IUseCase<TMove, ActionResult> play,
    required IUseCase<CurrentMatch, ActionResult> pause,
    required IUseCase<CurrentMatch, ActionResult> resume,
    required IUseCase<CurrentMatch, MatchSnapshot<TState>> read,
    required IViewModelMapper<TState, TViewModel> mapper,
    required IMatchView<TViewModel> view,
  }) async {
    await startGame();
    final presenter = MatchPresenter<TMove, TState, TViewModel>._(
      play,
      pause,
      resume,
      read,
      mapper,
      view,
    );
    await presenter._show();
    return presenter;
  }

  final IUseCase<TMove, ActionResult> _play;
  final IUseCase<CurrentMatch, ActionResult> _pause;
  final IUseCase<CurrentMatch, ActionResult> _resume;
  final IUseCase<CurrentMatch, MatchSnapshot<TState>> _read;
  final IViewModelMapper<TState, TViewModel> _mapper;
  final IMatchView<TViewModel> _view;

  /// Plays [move]. When the match accepts it, shows the new view model; a
  /// refused move shows nothing new. Gives back the match's answer.
  Future<ActionResult> play(TMove move) => _showIfAccepted(_play.execute(move));

  /// Runs [action] on the active match, then, like [play], shows the new
  /// view model; a refused action shows nothing new. Gives back the match's
  /// answer.
  ///
  /// The way in for what only some games can do: `main` gives Merge's and
  /// Fit's screens their undo and redo use cases, and the screen passes
  /// them here. It can only be given a use case, never the session itself.
  Future<ActionResult> apply(IUseCase<CurrentMatch, ActionResult> action) =>
      _showIfAccepted(action.execute(const CurrentMatch()));

  /// Pauses the match and shows it paused; the paused time is not counted.
  Future<ActionResult> pause() =>
      _showAfter(_pause.execute(const CurrentMatch()));

  /// Resumes a paused match and shows it playing again.
  Future<ActionResult> resume() =>
      _showAfter(_resume.execute(const CurrentMatch()));

  /// The match's playing time now, paused time excluded.
  ///
  /// A screen whose clock ticks between moves reads it once a second and
  /// redraws only its clock: nothing else changes between moves, so the
  /// match is not mapped and shown again for it.
  Future<Duration> elapsed() async =>
      (await _read.execute(const CurrentMatch())).elapsed;

  Future<ActionResult> _showIfAccepted(Future<ActionResult> action) async {
    final result = await action;
    if (!result.accepted) return result;
    await _show();
    return result;
  }

  Future<ActionResult> _showAfter(Future<ActionResult> action) async {
    final result = await action;
    await _show();
    return result;
  }

  Future<void> _show() async => _view.show(
    _mapper.toViewModel(await _read.execute(const CurrentMatch())),
  );
}
