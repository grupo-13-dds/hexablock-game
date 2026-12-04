import 'package:application/i_use_case.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:domain/engine/action_result.dart';

import 'i_match_presenter.dart';
import 'i_undo_controls.dart';

/// The [IUndoControls] of a match whose game can undo: the presenter's
/// controls, plus the game's undo and redo use cases run through it.
///
/// Composition over inheritance: it holds the presenter and delegates play,
/// pause, resume and the clock to it, and runs undo and redo through the
/// presenter's `apply`, so the screen sees the new view model after each.
/// It holds the presenter as an [IMatchPresenter], never the concrete
/// `MatchPresenter` (Dependency Inversion). `main` builds it only over a
/// match that can undo, since the undo use cases accept only such a match
/// (§3.2).
final class UndoControls<TInput> implements IUndoControls<TInput> {
  /// Creates the controls of [_presenter]'s match, which [_undo] and
  /// [_redo] take back and play again.
  UndoControls(this._presenter, this._undo, this._redo);

  final IMatchPresenter<TInput> _presenter;
  final IUseCase<CurrentMatchRequest, ActionResult> _undo;
  final IUseCase<CurrentMatchRequest, ActionResult> _redo;

  @override
  Future<bool> play(TInput input) => _presenter.play(input);

  @override
  Future<void> pause() => _presenter.pause();

  @override
  Future<void> resume() => _presenter.resume();

  @override
  Future<Duration> elapsed() => _presenter.elapsed();

  @override
  Future<void> restart() => _presenter.restart();

  @override
  Future<bool> undo() async => (await _presenter.apply(_undo)).accepted;

  @override
  Future<bool> redo() async => (await _presenter.apply(_redo)).accepted;
}
