import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/i_match_end_listener.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';

import '../../i_use_case.dart';
import '../../use_case_decorator.dart';

/// Runs an action on a match and, when the action ended the match, saves
/// its result as progress before giving back the action's answer (APP-09).
///
/// Decorator pattern: a concrete decorator. It applies an application
/// policy, "progress is saved when a match ends", around any action that
/// can end a match (a move, an undo, a redo), so no caller has to remember
/// it. It is not an aspect: saving is the application's own rule, not a
/// cross-cutting concern like logging. `main` wraps each game's actions with
/// it and that game's save; since the actions are generic, one class covers
/// every variant. The save it is given decides what a failing save does: in
/// `main` it is a `RetryProgressSaveUseCase`, which never throws.
final class SaveProgressOnMatchEndUseCase<TInput>
    extends UseCaseDecorator<TInput, ActionResult> {
  /// Wraps [inner], saving each ending it reports through [_save].
  SaveProgressOnMatchEndUseCase(super.inner, this._save);

  final IUseCase<GameResult, Optional<Progress>> _save;

  @override
  Future<ActionResult> execute(TInput input) async {
    final result = await inner.execute(input);
    final endings = _Endings();
    result.reportEndingTo(endings);
    for (final ending in endings.results) {
      await _save.execute(ending);
    }
    return result;
  }
}

/// Keeps the results an action reports it ended the match with, in order.
///
/// Observer pattern: the observer of one action's result.
final class _Endings implements IMatchEndListener {
  final List<GameResult> results = [];

  @override
  void onMatchEnded(GameResult result) => results.add(result);
}
