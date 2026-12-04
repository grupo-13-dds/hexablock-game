import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/engine/events/listener_failed.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_recorder.dart';
import 'package:domain/shared/optional.dart';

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
/// lost), the observers `main` gives it are subscribed to its three
/// channels, as `StartGameUseCase` does for a new match, and the slot holds
/// it; otherwise it runs [_start] with the
/// request, which `main` wraps so the new match is saved at once. A kept
/// match that cannot be read or rebuilt (a save from a broken write, or
/// one the game's rules no longer accept) is forgotten and a new match
/// starts, so a bad save never locks the game (LIN-13, MRG-13). Even when
/// forgetting the broken save fails too, the new match starts: its own save
/// replaces the broken one, and a failure of that save is logged by
/// `MatchSavingUseCase`, so this use case, business code, logs nothing.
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
  /// by [_recorder] into [_match], or runs [_start] when none is kept. A
  /// reopened match tells [turnObservers] what each move did,
  /// [matchObservers] the match's events and [failureObservers] each error
  /// an observer threw; [_start] connects its own.
  OpenGameUseCase(
    this._saves,
    this._recorder,
    this._match,
    this._start, {
    required List<IObserver<TEvent>> turnObservers,
    required List<IObserver<IMatchEvent>> matchObservers,
    required List<IObserver<ListenerFailed>> failureObservers,
  }) : _turnObservers = turnObservers,
       _matchObservers = matchObservers,
       _failureObservers = failureObservers;

  final ISavedMatchRepository<TMove, TState> _saves;
  final MatchRecorder<TCell, TMove, TPiece, TState, TEvent, TSession> _recorder;
  final IActiveMatchHolder<TSession> _match;
  final IUseCase<StartGameRequest, ActionResult> _start;
  final List<IObserver<TEvent>> _turnObservers;
  final List<IObserver<IMatchEvent>> _matchObservers;
  final List<IObserver<ListenerFailed>> _failureObservers;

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
        some: (record) => Optional.of(_recorder.restore(record)),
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
    _connect(session);
    _match.hold(session);
    return const ActionResult.accepted();
  }

  /// Subscribes the observers to every channel of [session], before it is
  /// held or started, so none misses an event.
  void _connect(TSession session) {
    for (final observer in _turnObservers) {
      session.subscribeTurns(observer);
    }
    for (final observer in _matchObservers) {
      session.subscribeMatch(observer);
    }
    for (final observer in _failureObservers) {
      session.subscribeFailures(observer);
    }
  }
}
