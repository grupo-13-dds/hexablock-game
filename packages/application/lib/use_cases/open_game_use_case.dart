import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_record.dart';
import 'package:domain/engine/match_recorder.dart';

import '../i_use_case.dart';
import '../ports/i_active_match_holder.dart';
import '../ports/i_saved_match_repository.dart';
import 'start_game_request.dart';

/// Opens a game without levels: continues the match the player left, or
/// starts a new one when none is kept (LIN-13, MRG-13).
///
/// One generic class for every game without levels: `main` creates one per
/// game with that game's saved-match port, recorder, active-match slot and
/// start, and nothing here names a game. When a match is kept, the
/// recorder rebuilds it (paused, or on its game-over screen when it was
/// lost) and the slot holds it; otherwise it runs [_start] with the
/// request, which `main` wraps so the new match is saved at once.
///
/// A restart is not this use case: "new game" and "retry" run the start
/// itself, so they deal a new match and replace the kept one instead of
/// reopening it (LIN-14, MRG-14).
final class OpenGameUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TSession extends IGameSession<TCell, TMove, TState>
>
    implements IUseCase<StartGameRequest, ActionResult> {
  /// Creates the use case that opens the match kept in [_saves], restored
  /// by [_recorder] into [_match], or runs [_start] when none is kept.
  OpenGameUseCase(this._saves, this._recorder, this._match, this._start);

  final ISavedMatchRepository<TMove, TState> _saves;
  final MatchRecorder<TCell, TMove, TPiece, TState, TSession> _recorder;
  final IActiveMatchHolder<TSession> _match;
  final IUseCase<StartGameRequest, ActionResult> _start;

  @override
  Future<ActionResult> execute(StartGameRequest input) async {
    final saved = await _saves.load();
    return saved.fold(some: _reopen, none: () => _start.execute(input));
  }

  Future<ActionResult> _reopen(MatchRecord<TMove, TState> record) async {
    _match.hold(_recorder.restore(record));
    return const ActionResult.accepted();
  }
}
