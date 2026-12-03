import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/saved_match_converter.dart';
import 'package:domain/shared/optional.dart';

import '../i_use_case.dart';
import '../ports/i_active_match_setter.dart';
import '../ports/i_saved_match_repository.dart';
import 'session_observers.dart';
import 'start_game_request.dart';

/// Opens a game without levels: continues the match the player left, or
/// starts a new one when none is kept (LIN-13, MRG-13).
///
/// One generic class for every game without levels: `main` creates one per
/// game with that game's saved-match port, converter, active-match slot and
/// start, and nothing here names a game. When a match is kept, the
/// converter rebuilds it (paused, or on its game-over screen when it was
/// lost), the observers `main` gives it are subscribed to its three
/// channels, as `StartGameUseCase` does for a new match, and it replaces
/// the slot's match; otherwise it runs [_start] with the
/// request, which `main` wraps so the new match is saved at once. A kept
/// match that cannot be read or rebuilt (a save from a broken write, or
/// one the game's rules no longer accept) is forgotten and a new match
/// starts, so a bad save never locks the game (LIN-13, MRG-13). Even when
/// forgetting the broken save fails too, the new match starts: its own save
/// replaces the broken one, and a failure of that save is logged by the
/// `LoggedUseCase` around `KeepMatchUseCase`, so this use case, business
/// code, logs nothing.
///
/// A restart is not this use case: "new game" and "retry" run the start
/// itself, so they deal a new match and replace the kept one instead of
/// reopening it (LIN-14, MRG-14).
final class OpenGameUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent,
  TSession extends IGameSession<TCell, TMove, TState, TEvent>
>
    implements IUseCase<StartGameRequest, ActionResult> {
  /// Creates the use case that opens the match kept in [_saves], restored
  /// by [_converter] into [_match], or runs [_start] when none is kept. A
  /// reopened match is connected to [_observers]; [_start] connects its
  /// own.
  OpenGameUseCase(
    this._saves,
    this._converter,
    this._match,
    this._start,
    this._observers,
  );

  final ISavedMatchRepository<TMove, TState> _saves;
  final SavedMatchConverter<TCell, TMove, TPiece, TState, TEvent, TSession>
  _converter;
  final IActiveMatchSetter<TSession> _match;
  final IUseCase<StartGameRequest, ActionResult> _start;
  final SessionObservers<TEvent> _observers;

  @override
  Future<ActionResult> execute(StartGameRequest input) async {
    final kept = await _restoreKept();
    return kept.fold(some: _reopen, none: () => _start.execute(input));
  }

  /// The kept match rebuilt, or nothing when none is kept. One that cannot
  /// be read or rebuilt is cleared and reads as nothing.
  Future<Optional<TSession>> _restoreKept() async {
    try {
      final saved = await _saves.load();
      return saved.fold<Optional<TSession>>(
        some: (savedMatch) => Optional.of(_converter.restore(savedMatch)),
        none: () => const Optional.none(),
      );
    } catch (_) {
      await _forgetBrokenSave();
      return const Optional.none();
    }
  }

  /// Forgets the kept match; a failure to do so is never thrown, so a
  /// broken save still falls back to a new match, whose own save replaces it.
  Future<void> _forgetBrokenSave() async {
    try {
      await _saves.clear();
    } catch (_) {
      // The new match's save overwrites the broken file.
    }
  }

  Future<ActionResult> _reopen(TSession session) async {
    _observers.connect(session);
    _match.replace(session);
    return const ActionResult.accepted();
  }
}
