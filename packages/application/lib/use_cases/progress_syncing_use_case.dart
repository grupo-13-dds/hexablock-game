import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import '../ports/remote_result.dart';
import '../use_case_decorator.dart';
import 'current_progress.dart';

/// Saves a play on the device and then syncs the game's progress with the
/// backend, giving back the progress the save gave (API-02).
///
/// Decorator pattern: a concrete decorator over the save, like
/// `ProgressSavingUseCase` over the actions. It applies the application's
/// sync policy, "every local save is followed by a sync", so no caller has
/// to remember it. The save always runs first and its answer is what the
/// caller gets: a sync that fails (offline, nobody signed in) is a
/// [RemoteResult] failure this decorator lets go, and the next save or the
/// next launch sends everything again. `main` wraps each game's save with
/// it and that game's `SyncProgressUseCase`.
final class ProgressSyncingUseCase
    extends UseCaseDecorator<GameResult, Progress> {
  /// Wraps [inner], a save, following each save with [_sync].
  ProgressSyncingUseCase(super.inner, this._sync);

  final IUseCase<CurrentProgress, RemoteResult<Progress>> _sync;

  @override
  Future<Progress> execute(GameResult input) async {
    final saved = await inner.execute(input);
    await _sync.execute(const CurrentProgress());
    return saved;
  }
}
