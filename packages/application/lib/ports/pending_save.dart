import 'package:domain/engine/game_result.dart';

/// A game's result whose save failed, with how many retries of it have
/// failed since (APP-09).
///
/// Immutable. It is a handle, not a value: an `IPendingSaves` store gives
/// it out from `all` and finds it again by the same object when it is told
/// the result was saved, failed again or is given up, so two pending saves
/// of equal results stay apart.
final class PendingSave {
  /// Creates the pending save of [result], which has failed [failures]
  /// retries.
  const PendingSave(this.result, {this.failures = 0});

  /// The result still to save.
  final GameResult result;

  /// How many retries of it have failed; the first save is not counted.
  final int failures;
}
