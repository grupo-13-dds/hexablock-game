import 'dart:async';

import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import '../ports/i_logger.dart';
import 'i_pending_saves.dart';

/// Keeps the results of a game whose save failed and saves them later,
/// silently (APP-09).
///
/// It is not a decorator: it changes the output type, from the progress to
/// "the progress after the save, or nothing yet". It holds the game's
/// unsaved results in memory (closing the app forgets them) and saves them,
/// oldest first, each time it runs: when a new result arrives and when
/// [savePending] is called, which `main` does every 10 seconds and when the
/// app is hidden or comes back to the foreground. A save that fails with an
/// exception (a full disk, a file it cannot read) is logged by kind and left
/// pending, so the move that ended the match completes normally; one result
/// that keeps failing never holds back the others, and after [maxAttempts]
/// failed saves it is given up, with a log line, so a lasting failure (a
/// corrupt progress file) does not retry forever. An `Error`, a bug rather
/// than a failure that can pass, is not caught. The save it is given is the
/// game's own,
/// followed by its sync, so a retry that works also reaches the
/// leaderboard. Runs are serialized, so a retry and a new result never
/// drain the list at the same time.
final class RetryingProgressSaveUseCase
    implements IUseCase<GameResult, Optional<Progress>>, IPendingSaves {
  /// Creates it over [_save], logging each failed save into [_logger].
  RetryingProgressSaveUseCase(this._save, this._logger);

  final IUseCase<GameResult, Progress> _save;
  final ILogger _logger;
  final List<_Unsaved> _pending = [];

  /// How many failed saves a result gets before it is given up: five
  /// minutes when only the 10-second retry runs, sooner when new results,
  /// hiding or reopening the app add tries.
  static const maxAttempts = 30;
  Future<void> _lastRun = Future<void>.value();

  /// Adds [input] to the unsaved results and saves them all, oldest first.
  /// Gives back the last progress saved, or nothing when no save worked.
  @override
  Future<Optional<Progress>> execute(GameResult input) => _afterLastRun(() {
    _pending.add(_Unsaved(input));
    return _drain();
  });

  /// Saves the results still unsaved, oldest first, adding nothing. Gives
  /// back the last progress saved, or nothing when none was pending or no
  /// save worked.
  @override
  Future<Optional<Progress>> savePending() => _afterLastRun(_drain);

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
      } on Error {
        // A bug, not a failure that can pass: the result is dropped so it
        // never holds back the others, and the error goes on to be seen.
        _pending.remove(unsaved);
        rethrow;
      } on Exception catch (error) {
        unsaved.failures++;
        if (unsaved.failures >= maxAttempts) {
          _pending.remove(unsaved);
          _logger.log(
            'A best was given up after $maxAttempts failed saves: '
            '${error.runtimeType}',
          );
        } else {
          _logger.log(
            'The progress could not be saved yet, it will be retried: '
            '${error.runtimeType}',
          );
        }
      }
    }
    return saved;
  }
}

/// A result not saved yet, with the failed saves it has had.
final class _Unsaved {
  _Unsaved(this.result);

  final GameResult result;
  int failures = 0;
}
