import 'package:domain/engine/game_result.dart';

import 'pending_save.dart';

/// The results of one game whose save failed, kept until a retry saves
/// them (APP-09).
///
/// `RetryProgressSaveUseCase` adds a result whose save failed, and
/// `SavePendingProgressUseCase` retries each one and tells the store how it
/// went. Neither keeps the results itself: where they are kept is this
/// port's adapter (`InMemoryPendingSaves` in `main`, which closing the app
/// forgets), so a store that survives a restart is a new adapter and no use
/// case changes (DIP).
abstract interface class IPendingSaves {
  /// Whether a result is still waiting to be saved, so a caller that runs
  /// on a timer can skip a run with nothing to do (and log nothing).
  bool get hasPending;

  /// Keeps [result], whose save failed, with no failed retry yet.
  Future<void> add(GameResult result);

  /// The results still waiting, oldest first.
  Future<List<PendingSave>> all();

  /// Forgets [save], whose retry worked.
  Future<void> saved(PendingSave save);

  /// Counts one more failed retry of [save], which stays waiting.
  Future<void> failed(PendingSave save);

  /// Forgets [save], which is given up.
  Future<void> forget(PendingSave save);
}
