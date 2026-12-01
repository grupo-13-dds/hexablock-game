import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_recorder.dart';

import '../ports/i_active_match.dart';
import '../ports/i_saved_match_repository.dart';
import '../use_case_decorator.dart';

/// Runs an action on a match and, when the match accepted it, keeps the
/// match as it now stands, or forgets it when the action won the match
/// (LIN-13, MRG-13, MRG-14).
///
/// Decorator pattern: a concrete decorator, like `ProgressSavingUseCase`,
/// and like it an application policy, not an aspect. `main` wraps every
/// action of a game without levels that changes its match (the start, so a
/// new game replaces the kept one; a move; an undo; a redo; a pause) with
/// it, that game's recorder and its saved-match port; since the actions
/// are generic, one class covers every such game. A refused action changed
/// nothing, so nothing is saved. A lost match is kept, so it reopens on its
/// game-over screen until a new game replaces it; a won one is forgotten,
/// so the next opening starts a new game, while the victory screen still
/// shows. Which phases can still be come back to is the domain's answer
/// (`MatchPhase.canContinue`); this class only saves or clears on it. The
/// high score is not its business: `ProgressSavingUseCase` saves it when a
/// match ends (LIN-12, MRG-12). A failing save reaches the caller
/// unchanged.
final class MatchSavingUseCase<
  TInput,
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TSession extends IGameSession<TCell, TMove, TState>
>
    extends UseCaseDecorator<TInput, ActionResult> {
  /// Wraps [inner], keeping the match in [_match] in [_saves] through
  /// [_recorder] after each action it accepts.
  MatchSavingUseCase(super.inner, this._match, this._recorder, this._saves);

  final IActiveMatch<TSession> _match;
  final MatchRecorder<TCell, TMove, TPiece, TState, TSession> _recorder;
  final ISavedMatchRepository<TMove, TState> _saves;

  @override
  Future<ActionResult> execute(TInput input) async {
    final result = await inner.execute(input);
    if (!result.accepted) return result;
    final session = _match.current;
    if (session.phase.canContinue) {
      await _saves.save(_recorder.capture(session));
    } else {
      await _saves.clear();
    }
    return result;
  }
}
