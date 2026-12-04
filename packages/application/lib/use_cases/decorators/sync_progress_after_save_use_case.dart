import 'dart:async';

import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/progress.dart';

import '../../i_use_case.dart';
import '../../ports/remote_result.dart';
import '../../use_case_decorator.dart';
import '../current_progress_request.dart';

/// Saves a play on the device and then syncs the game's progress with the
/// backend, giving back the progress the save gave (API-02).
///
/// Decorator pattern: a concrete decorator over the save, like
/// `SaveProgressOnMatchEndUseCase` over the actions. It applies the application's
/// sync policy, "every local save is followed by a sync", so no caller has
/// to remember it. The save always runs first and its answer is what the
/// caller gets, as soon as the local save is done: the sync starts then
/// but is not waited for, so a move that ends a match never waits for the
/// network (up to the call's deadline). A sync that fails (offline, nobody
/// signed in) is a [RemoteResult] failure this decorator lets go, and one
/// that throws is caught silently, so it never reaches the caller or the
/// zone as an uncaught error: the `LoggedUseCase` `main` puts around the
/// sync has already logged it, and the next save or the next launch sends
/// everything again. `main` wraps each game's save with it and that game's
/// logged `SyncProgressUseCase`.
final class SyncProgressAfterSaveUseCase
    extends UseCaseDecorator<GameResult, Progress> {
  /// Wraps [inner], a save, following each save with [_sync].
  SyncProgressAfterSaveUseCase(super.inner, this._sync);

  final IUseCase<CurrentProgressRequest, RemoteResult<Progress>> _sync;

  @override
  Future<Progress> execute(GameResult input) async {
    final saved = await inner.execute(input);
    // Not awaited: the save never waits for the network.
    unawaited(_syncSilently());
    return saved;
  }

  Future<void> _syncSilently() async {
    try {
      await _sync.execute(const CurrentProgressRequest());
    } catch (_) {
      // Logged by the LoggedUseCase around the sync, and offline play must
      // not fail a save, so the error stops here.
    }
  }
}
