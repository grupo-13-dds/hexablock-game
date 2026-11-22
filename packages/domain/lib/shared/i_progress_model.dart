import '../engine/game_result.dart';
import 'progress.dart';

/// Decides how a finished play changes the saved progress.
///
/// Strategy pattern: the strategy. A variant picks best score or best stars per
/// level without the code that saves progress knowing.
abstract interface class IProgressModel {
  /// Returns the progress after [result], given the [saved] progress.
  Progress record(Progress saved, GameResult result);
}
