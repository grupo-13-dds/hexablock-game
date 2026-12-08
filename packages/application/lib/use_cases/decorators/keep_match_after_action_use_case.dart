import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/states/match_phase.dart';

import '../../i_use_case.dart';
import '../../use_case_decorator.dart';
import '../current_match_request.dart';

/// Runs an action on a match and, when the match accepted it, keeps the
/// match as it now stands through `KeepMatchUseCase` (LIN-13, MRG-13,
/// MRG-14).
///
/// Decorator pattern: a concrete decorator, like
/// `SaveProgressOnMatchEndUseCase`, and like it an application policy, not
/// an aspect. `main` wraps every action of a game without levels that
/// changes its match (the start, so a new game replaces the kept one; a
/// move; an undo; a redo; a pause; Merge's resume, since keeping playing a
/// won match resumes it) with it and that game's logged
/// `KeepMatchUseCase`; since the actions are generic, one class covers
/// every such game. A refused action changed nothing, so nothing is kept.
/// The high score is not its business: `SaveProgressOnMatchEndUseCase`
/// saves it when a match ends (LIN-12, MRG-12).
///
/// A keep that fails never fails the action: the match already accepted
/// it, so the caller still gets the action's own result and shows it, and
/// the save keeps the last match it could write (LIN-13, MRG-13). The
/// failure stops here silently, since the `LoggedUseCase` around the keep
/// has logged it. When the action itself throws, nothing is kept and the
/// last good match stays on disk: the progress save `main` puts inside
/// never throws, so a throw here is a bug in the move, whose half-changed
/// match must not be kept.
final class KeepMatchAfterActionUseCase<TInput>
    extends UseCaseDecorator<TInput, ActionResult> {
  /// Wraps [inner], running [_keep] after each action it accepts.
  KeepMatchAfterActionUseCase(super.inner, this._keep);

  final IUseCase<CurrentMatchRequest, MatchPhase> _keep;

  @override
  Future<ActionResult> execute(TInput input) async {
    final result = await inner.execute(input);
    if (!result.accepted) return result;
    try {
      await _keep.execute(const CurrentMatchRequest());
    } catch (_) {
      // Logged by the LoggedUseCase around the keep, and must not fail an
      // action the match accepted, so the error stops here.
    }
    return result;
  }
}
