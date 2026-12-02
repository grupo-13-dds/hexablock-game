import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_recorder.dart';

import '../../ports/i_active_match.dart';
import '../../ports/i_logger.dart';
import '../../ports/i_saved_match_repository.dart';
import '../../use_case_decorator.dart';

/// Runs an action on a match and, when the match accepted it, keeps the
/// match as it now stands, or forgets it when the action won the match
/// (LIN-13, MRG-13, MRG-14).
///
/// Decorator pattern: a concrete decorator, like `SaveProgressOnMatchEndUseCase`,
/// and like it an application policy, not an aspect. `main` wraps every
/// action of a game without levels that changes its match (the start, so a
/// new game replaces the kept one; a move; an undo; a redo; a pause) with
/// it, that game's recorder and its saved-match port; since the actions
/// are generic, one class covers every such game. A refused action changed
/// nothing, so nothing is saved. A lost match is kept, so it reopens on its
/// game-over screen until a new game replaces it; a won one is forgotten,
/// so the next opening starts a new game, while the victory screen still
/// shows. Which phases can still be come back to is the domain's answer
/// (`MatchPhase.isKept`); this class only saves or clears on it. The
/// high score is not its business: `SaveProgressOnMatchEndUseCase` saves it when a
/// match ends (LIN-12, MRG-12). A failing save or clear never fails the
/// action: the match already accepted it, so the caller still gets the
/// action's own result and shows it, and the failure goes to the logger;
/// the save keeps the last match it could write (LIN-13, MRG-13). When the
/// action itself throws, nothing is written and the last good match stays
/// on disk: the progress save `main` puts inside never throws, so a throw
/// here is a bug in the move, whose half-changed match must not be kept.
final class KeepMatchAfterActionUseCase<
  TInput,
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent,
  TSession extends IGameSession<TCell, TMove, TState, TEvent>
>
    extends UseCaseDecorator<TInput, ActionResult> {
  /// Wraps [inner], keeping the match in [_match] in [_saves] through
  /// [_recorder] after each action it accepts, and logging into [_logger]
  /// a save that fails.
  KeepMatchAfterActionUseCase(
    super.inner,
    this._match,
    this._recorder,
    this._saves,
    this._logger,
  );

  final IActiveMatch<TSession> _match;
  final MatchRecorder<TCell, TMove, TPiece, TState, TEvent, TSession> _recorder;
  final ISavedMatchRepository<TMove, TState> _saves;
  final ILogger _logger;

  @override
  Future<ActionResult> execute(TInput input) async {
    final result = await inner.execute(input);
    if (!result.accepted) return result;
    try {
      await _keep(_match.current);
    } catch (error) {
      _logger.log('The match could not be kept: ${error.runtimeType}');
    }
    return result;
  }

  /// Saves [session], or forgets it when it can no longer be come back to.
  Future<void> _keep(TSession session) => session.phase.isKept
      ? _saves.save(_recorder.capture(session))
      : _saves.clear();
}
