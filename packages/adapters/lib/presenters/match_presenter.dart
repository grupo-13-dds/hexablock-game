import 'package:application/i_use_case.dart';
import 'package:application/use_cases/current_match.dart';
import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/engine/action_result.dart';

import '../mappers/i_input_mapper.dart';
import '../mappers/i_view_model_mapper.dart';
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
/// playing time (`ReadElapsedUseCase`), so a tick copies no state. Saving the progress when a
/// match ends is the application's policy, so it belongs to the use cases
/// `main` gives it (`ProgressSavingUseCase`), not to the presenter. The two
/// parts that differ per game come from the mappers `main` gives it: the
/// [IInputMapper] turns the screen's input into the game's move, and the
/// [IViewModelMapper] turns the match into the view model. So one class
/// presents Lines, Merge and Fit, and the screen, which holds it as its
/// [IMatchControls], names no domain type. The controls built on it hold
/// it as its [IMatchPresenter].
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
  /// model.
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
    required IUseCase<CurrentMatch, ActionResult> pause,
    required IUseCase<CurrentMatch, ActionResult> resume,
    required IUseCase<CurrentMatch, MatchSnapshot<TState>> read,
    required IUseCase<CurrentMatch, Duration> elapsed,
    required IInputMapper<TState, TInput, TMove> inputMapper,
    required IViewModelMapper<TState, TViewModel> mapper,
    required IMatchView<TViewModel> view,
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
    );
    await presenter._show();
    return presenter;
  }

  final Future<ActionResult> Function() _restart;
  final IUseCase<TMove, ActionResult> _play;
  final IUseCase<CurrentMatch, ActionResult> _pause;
  final IUseCase<CurrentMatch, ActionResult> _resume;
  final IUseCase<CurrentMatch, MatchSnapshot<TState>> _read;
  final IUseCase<CurrentMatch, Duration> _elapsed;
  final IInputMapper<TState, TInput, TMove> _inputMapper;
  final IViewModelMapper<TState, TViewModel> _mapper;
  final IMatchView<TViewModel> _view;

  /// Plays the move [input] stands for in the match as it is now. When the
  /// match accepts it, shows the new view model; a refused move shows
  /// nothing new. Gives back whether the match accepted it.
  @override
  Future<bool> play(TInput input) async {
    final match = await _read.execute(const CurrentMatch());
    final move = _inputMapper.toMove(input, match.state);
    final result = await _showIfAccepted(_play.execute(move));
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
  Future<ActionResult> apply(IUseCase<CurrentMatch, ActionResult> action) =>
      _showIfAccepted(action.execute(const CurrentMatch()));

  /// Pauses the match and shows it paused; the paused time is not counted.
  @override
  Future<void> pause() => _showAfter(_pause.execute(const CurrentMatch()));

  /// Resumes a paused match and shows it playing again.
  @override
  Future<void> resume() => _showAfter(_resume.execute(const CurrentMatch()));

  /// Deals a new match with the restart `main` gave and shows it.
  ///
  /// Throws [StateError], with the match's reason, when the new match
  /// refuses its start; nothing new is shown then.
  @override
  Future<void> restart() async {
    _refusalOf(await _restart());
    await _show();
  }

  /// The match's playing time now, paused time excluded.
  ///
  /// A screen whose clock ticks between moves reads it once a second and
  /// redraws only its clock: nothing else changes between moves, so the
  /// match is neither read whole nor mapped and shown again for it.
  @override
  Future<Duration> elapsed() => _elapsed.execute(const CurrentMatch());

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

  Future<void> _showAfter(Future<ActionResult> action) async {
    await action;
    await _show();
  }

  Future<void> _show() async => _view.show(
    _mapper.toViewModel(await _read.execute(const CurrentMatch())),
  );
}
