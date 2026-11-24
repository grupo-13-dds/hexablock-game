import 'package:application/i_use_case.dart';
import 'package:application/use_cases/apply_move_request.dart';
import 'package:domain/capabilities/i_pausable.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/shared/progress.dart';

import '../mappers/i_view_model_mapper.dart';
import 'i_match_view.dart';
import 'match_snapshot.dart';

/// Runs one match of any game for its screen: plays moves, pauses and
/// resumes, applies the actions its game alone offers (undo and redo),
/// saves the progress when the match ends, and shows a new view model after
/// each change.
///
/// Every action goes through an application use case (AGENTS.md, rule 9);
/// the presenter never touches the engine. The one part that differs per
/// game, the view model, comes from the [IViewModelMapper] `main` gives it,
/// so one class presents Lines, Merge and Fit.
///
/// [TSession] is the session type the game's factory makes, kept as
/// `StartGameUseCase` returns it: an `UndoableGameSession` for Merge and
/// Fit, a `GameSession` for Lines. So an undo written for Merge's match
/// compiles, and the same undo written for Lines' does not (§3.2), with no
/// type check (AGENTS.md, rule 7).
final class MatchPresenter<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TSession extends IGameSession<TCell, TMove, TState>,
  TViewModel
> {
  MatchPresenter._(
    this._session,
    this._applyMove,
    this._pause,
    this._resume,
    this._saveProgress,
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
  /// The other use cases are the ones the match needs: [applyMove],
  /// [pause], [resume], and [saveProgress] for the result its end
  /// announces. [mapper] turns the game's state into [view]'s view model.
  static Future<MatchPresenter<TCell, TMove, TState, TSession, TViewModel>>
  start<
    TCell extends IClonable<TCell>,
    TMove extends Object,
    TState extends IGameState<TCell, TState>,
    TSession extends IGameSession<TCell, TMove, TState>,
    TViewModel
  >({
    required Future<TSession> Function() startGame,
    required IUseCase<ApplyMoveRequest<TCell, TMove, TState>, ActionResult>
    applyMove,
    required IUseCase<IPausable, ActionResult> pause,
    required IUseCase<IPausable, ActionResult> resume,
    required IUseCase<GameResult, Progress> saveProgress,
    required IViewModelMapper<TState, TViewModel> mapper,
    required IMatchView<TViewModel> view,
  }) async {
    final session = await startGame();
    final presenter =
        MatchPresenter<TCell, TMove, TState, TSession, TViewModel>._(
          session,
          applyMove,
          pause,
          resume,
          saveProgress,
          mapper,
          view,
        );
    session.subscribe(presenter._endings);
    presenter._show();
    return presenter;
  }

  final TSession _session;
  final IUseCase<ApplyMoveRequest<TCell, TMove, TState>, ActionResult>
  _applyMove;
  final IUseCase<IPausable, ActionResult> _pause;
  final IUseCase<IPausable, ActionResult> _resume;
  final IUseCase<GameResult, Progress> _saveProgress;
  final IViewModelMapper<TState, TViewModel> _mapper;
  final IMatchView<TViewModel> _view;
  final _MatchEndings _endings = _MatchEndings();

  /// Plays [move]. When the match accepts it, saves the result if the move
  /// ended the match, then shows the new view model; a refused move shows
  /// nothing new. Gives back the match's answer.
  Future<ActionResult> play(TMove move) =>
      apply((session) => _applyMove.execute(ApplyMoveRequest(session, move)));

  /// Runs [action] on the match's session, then, like [play], saves the
  /// result if the action ended the match and shows the new view model; a
  /// refused action shows nothing new. Gives back the match's answer.
  ///
  /// The way in for what only some games can do: `main` writes Merge's undo
  /// as `(session) => undo.execute(session)`, which compiles because
  /// Merge's [TSession] is `IUndoable`.
  Future<ActionResult> apply(
    Future<ActionResult> Function(TSession session) action,
  ) async {
    final result = await action(_session);
    if (!result.accepted) return result;
    for (final ending in _endings.takeAll()) {
      await _saveProgress.execute(ending);
    }
    _show();
    return result;
  }

  /// Pauses the match and shows it paused; the paused time is not counted.
  Future<ActionResult> pause() => _showAfter(_pause.execute(_session));

  /// Resumes a paused match and shows it playing again.
  Future<ActionResult> resume() => _showAfter(_resume.execute(_session));

  Future<ActionResult> _showAfter(Future<ActionResult> action) async {
    final result = await action;
    _show();
    return result;
  }

  /// The match's playing time now, paused time excluded.
  ///
  /// A screen whose clock ticks between moves reads it once a second and
  /// redraws only its clock: nothing else changes between moves, so the
  /// match is not mapped and shown again for it.
  Duration get elapsed => _session.elapsed;

  void _show() => _view.show(
    _mapper.toViewModel(
      MatchSnapshot(
        state: _session.copyState(),
        phase: _session.phase,
        moves: _session.moves,
        elapsed: _session.elapsed,
      ),
    ),
  );
}

/// Keeps the result of the match's end until the presenter saves it.
///
/// Observer pattern: an observer of the session. The session announces the
/// end while the move is still being played, so the presenter saves it
/// afterwards, in order, where a failure reaches the caller.
final class _MatchEndings implements IDomainEventListener {
  final List<GameResult> _results = [];

  @override
  void onEvent(IDomainEvent event) {
    switch (event) {
      case MatchWon(:final result):
        _results.add(result);
      case MatchLost(:final result):
        _results.add(result);
    }
  }

  /// The results not yet taken, oldest first; none are kept afterwards.
  List<GameResult> takeAll() {
    final taken = List<GameResult>.of(_results);
    _results.clear();
    return taken;
  }
}
