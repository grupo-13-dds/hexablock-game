import 'dart:async';

import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/progress.dart';

import '../../i_use_case.dart';
import '../../ports/i_logger.dart';
import '../../ports/remote_result.dart';
import '../../use_case_decorator.dart';
import '../current_progress.dart';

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
/// that throws is logged and never reaches the caller or the zone as an
/// uncaught error; the next save or the next launch sends everything
/// again. `main` wraps each game's save with it, that game's
/// `SyncProgressUseCase` and the logger.
final class SyncProgressAfterSaveUseCase
    extends UseCaseDecorator<GameResult, Progress> {
  /// Wraps [inner], a save, following each save with [_sync], and logging
  /// into [_logger] a sync that throws.
  SyncProgressAfterSaveUseCase(super.inner, this._sync, this._logger);

  final IUseCase<CurrentProgress, RemoteResult<Progress>> _sync;
  final ILogger _logger;

  @override
  Future<Progress> execute(GameResult input) async {
    final saved = await inner.execute(input);
    unawaited(_syncWithoutFailing());
    return saved;
  }

  Future<void> _syncWithoutFailing() async {
    try {
      await _sync.execute(const CurrentProgress());
    } catch (error) {
      _logger.log('The progress could not be synced: ${error.runtimeType}');
    }
  }
}
