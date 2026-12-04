import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';

/// Results a game could not save yet, which can be saved again (APP-09).
///
/// `SavePendingProgressUseCase` depends on this abstraction, not on the
/// class that keeps the results (`RetryingProgressSaveUseCase`), so the
/// retry can change without touching the use case (DIP).
abstract interface class IPendingSaves {
  /// Saves the results still unsaved, oldest first. Gives back the last
  /// progress saved, or nothing when none was pending or no save worked.
  Future<Optional<Progress>> savePending();
}
