import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';

import '../../i_use_case.dart';
import '../../ports/i_pending_saves.dart';

/// Saves a game's result and, when the save fails, leaves it for a later
/// retry instead of failing, silently (APP-09).
///
/// It wraps a save, so it lives with the decorators, but it is not one: it
/// changes the output type, from the progress to "the progress after the
/// save, or nothing yet". A save that fails, for any reason (a full disk, a
/// file it cannot read, a bug), is added to the game's [IPendingSaves], so
/// the move that ended the match completes normally and [execute] does not
/// throw for it. It logs nothing itself: the `LoggedUseCase` `main` puts around
/// the save has logged the failure. It keeps nothing: the store keeps the
/// result, and `SavePendingProgressUseCase` retries it. The save it is given
/// is the game's own, followed by its sync, so a save that works also
/// reaches the leaderboard.
final class RetryProgressSaveUseCase
    implements IUseCase<GameResult, Optional<Progress>> {
  /// Creates it over [_save], keeping what fails in [_pending].
  RetryProgressSaveUseCase(this._save, this._pending);

  final IUseCase<GameResult, Progress> _save;
  final IPendingSaves _pending;

  /// Saves [input]. Gives back the progress saved, or nothing when the save
  /// failed and [input] was left for a retry. Never throws for a failed
  /// save; it throws only if the store itself cannot keep [input], which
  /// the in-memory store `main` gives never does.
  @override
  Future<Optional<Progress>> execute(GameResult input) async {
    try {
      return Optional.of(await _save.execute(input));
    } catch (_) {
      // Logged by the LoggedUseCase around the save; retried later.
      await _pending.add(input);
      return const Optional.none();
    }
  }
}
