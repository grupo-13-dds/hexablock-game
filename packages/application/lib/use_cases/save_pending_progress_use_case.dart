import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import 'current_progress_request.dart';
import '../ports/i_pending_saves.dart';

/// Saves the results a game could not save before, giving back the progress
/// after the save, or nothing yet (APP-09).
///
/// The request `main` fires every 10 seconds, when the app is hidden and
/// when it returns to the foreground, so the retry stays an application use
/// case and no timer reaches the save directly. It depends on
/// [IPendingSaves], not on the class that keeps the results (DIP).
final class SavePendingProgressUseCase
    implements IUseCase<CurrentProgressRequest, Optional<Progress>> {
  /// Creates it over the [_saves] of one game.
  SavePendingProgressUseCase(this._saves);

  final IPendingSaves _saves;

  @override
  Future<Optional<Progress>> execute(CurrentProgressRequest input) =>
      _saves.savePending();
}
