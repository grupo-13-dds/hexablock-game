import 'game_result.dart';

/// Someone who wants to hear that an action ended the match, and with which
/// result: the application layer, which saves it as progress.
///
/// Observer pattern: the observer. An `ActionResult` tells it the ending
/// the action caused (`ActionResult.reportEndingTo`), so the caller of an
/// action learns of the end without reading the match's events or testing
/// their types.
abstract interface class IMatchEndListener {
  /// Called with the [result] the match ended with.
  void onMatchEnded(GameResult result);
}
