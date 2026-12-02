import 'dart:async';

import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';

import '../../i_use_case.dart';
import '../../ports/i_pending_saves.dart';

/// Keeps the results of a game whose save failed and saves them later,
/// silently (APP-09).
///
/// It wraps a save, so it lives with the decorators, but it is not one: it
/// changes the output type, from the progress to "the progress after the
/// save, or nothing yet". It holds the game's unsaved results in memory
/// (closing the app forgets them) and saves them, oldest first, each time it
/// runs: when a new result arrives and when [savePending] is called, which
/// `main` does every 10 seconds while a result is pending and when the app
/// is hidden or comes back to the foreground.
///
/// A save that fails, for any reason (a full disk, a file it cannot read, a
/// bug), is left pending, so the move that ended the match completes
/// normally and [execute] never throws. It logs nothing itself: the
/// `LoggedUseCase` `main` puts around the save has logged each failure. One
/// result that keeps failing never holds back the others. A result that
/// has failed [maxAttempts] times is given up by the next [savePending],
/// which throws a [StateError] naming how many it gave up, after it has
/// tried the others; the `LoggedUseCase` around the pending save logs it.
/// So a lasting failure (a corrupt progress file, a bug) is not retried
/// forever. The save it is given is the game's own, followed by its sync,
/// so a retry that works also reaches the leaderboard. Runs are
/// serialized, so a retry and a new result never drain the list at the same
/// time.
final class RetryProgressSaveUseCase
    implements IUseCase<GameResult, Optional<Progress>>, IPendingSaves {
  /// Creates it over [_save].
  RetryProgressSaveUseCase(this._save);

  final IUseCase<GameResult, Progress> _save;
  final List<_Unsaved> _pending = [];

  /// How many failed saves a result gets before it is given up: five
  /// minutes when only the 10-second retry runs, sooner when new results,
  /// hiding or reopening the app add tries.
  static const maxAttempts = 30;
  Future<void> _lastRun = Future<void>.value();

  /// Adds [input] to the unsaved results and saves them all, oldest first.
  /// Gives back the last progress saved, or nothing when no save worked.
  /// Never throws.
  @override
  Future<Optional<Progress>> execute(GameResult input) => _afterLastRun(() {
    _pending.add(_Unsaved(input));
    return _drain();
  });

  @override
  bool get hasPending => _pending.isNotEmpty;

  /// Saves the results still unsaved, oldest first, adding nothing. Gives
  /// back the last progress saved, or nothing when none was pending or no
  /// save worked. Throws a [StateError] when it gave up a result that had
  /// failed [maxAttempts] times.
  @override
  Future<Optional<Progress>> savePending() => _afterLastRun(() async {
    final saved = await _drain();
    _giveUpExhausted();
    return saved;
  });

  Future<Optional<Progress>> _afterLastRun(
    Future<Optional<Progress>> Function() run,
  ) {
    final next = _lastRun.then((_) => run());
    _lastRun = next.then((_) {}, onError: (Object _) {});
    return next;
  }

  Future<Optional<Progress>> _drain() async {
    Optional<Progress> saved = const Optional.none();
    for (final unsaved in List.of(_pending)) {
      try {
        saved = Optional.of(await _save.execute(unsaved.result));
        _pending.remove(unsaved);
      } catch (_) {
        // Logged by the LoggedUseCase around the save; retried later.
        unsaved.failures++;
      }
    }
    return saved;
  }

  void _giveUpExhausted() {
    final exhausted = [
      for (final unsaved in _pending)
        if (unsaved.failures >= maxAttempts) unsaved,
    ];
    if (exhausted.isEmpty) return;
    _pending.removeWhere(exhausted.contains);
    throw StateError(
      '${exhausted.length} bests given up after $maxAttempts failed saves',
    );
  }
}

/// A result not saved yet, with the failed saves it has had.
final class _Unsaved {
  _Unsaved(this.result);

  final GameResult result;
  int failures = 0;
}
