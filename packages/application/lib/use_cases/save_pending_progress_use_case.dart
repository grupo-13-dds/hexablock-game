import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import '../ports/i_pending_saves.dart';
import 'current_progress_request.dart';

/// Saves again the results a game could not save before, giving back the
/// progress after the last save that worked, or nothing yet (APP-09).
///
/// The request `main` fires every 10 seconds while a result is pending, and
/// when the app is hidden or returns to the foreground, so the retry stays
/// an application use case and no timer reaches the save directly. It
/// retries each result of the [IPendingSaves] store, oldest first, and
/// tells the store how each went; one result that keeps failing never
/// holds back the others. A result whose retry has failed [maxAttempts]
/// times is given up, after the others were tried, and the run throws a
/// [StateError] naming how many it gave up, which the `LoggedUseCase`
/// around it logs. So a lasting failure (a corrupt progress file, a bug) is
/// not retried forever. A result that fails again is not logged by this
/// class: the `LoggedUseCase` around the save has logged it.
final class SavePendingProgressUseCase
    implements IUseCase<CurrentProgressRequest, Optional<Progress>> {
  /// Creates it over one game's [_pending] results and its [_save].
  SavePendingProgressUseCase(this._pending, this._save);

  final IPendingSaves _pending;
  final IUseCase<GameResult, Progress> _save;

  /// How many failed retries a result gets before it is given up: five
  /// minutes when only the 10-second retry runs, sooner when hiding or
  /// reopening the app adds tries.
  static const maxAttempts = 30;

  @override
  Future<Optional<Progress>> execute(CurrentProgressRequest input) async {
    Optional<Progress> saved = const Optional.none();
    for (final pending in await _pending.all()) {
      final Progress progress;
      try {
        progress = await _save.execute(pending.result);
      } catch (_) {
        // Logged by the LoggedUseCase around the save; retried later.
        await _pending.failed(pending);
        continue;
      }
      // Outside the save's try: a store that fails here is not taken for a
      // failed save, so a saved best is never retried or given up.
      saved = Optional.of(progress);
      await _pending.saved(pending);
    }
    await _giveUpExhausted();
    return saved;
  }

  Future<void> _giveUpExhausted() async {
    final exhausted = [
      for (final pending in await _pending.all())
        if (pending.failures >= maxAttempts) pending,
    ];
    if (exhausted.isEmpty) return;
    for (final pending in exhausted) {
      await _pending.forget(pending);
    }
    throw StateError(
      '${exhausted.length} bests given up after $maxAttempts failed retries',
    );
  }
}
