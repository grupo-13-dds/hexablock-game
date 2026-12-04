import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';

/// Results a game could not save yet, which can be saved again (APP-09).
///
/// `SavePendingProgressUseCase` depends on this abstraction, not on the
/// class that keeps the results (`RetryProgressSaveUseCase`), so the
/// retry can change without touching the use case (DIP).
abstract interface class IPendingSaves {
  /// Whether a result is still waiting to be saved, so a caller that runs
  /// on a timer can skip a run with nothing to do (and log nothing).
  bool get hasPending;

  /// Saves the results still unsaved, oldest first. Gives back the last
  /// progress saved, or nothing when none was pending or no save worked.
  /// Throws a [StateError] when it gave up a result that kept failing.
  Future<Optional<Progress>> savePending();
}
