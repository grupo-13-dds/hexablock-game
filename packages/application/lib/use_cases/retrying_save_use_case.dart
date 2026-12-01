import 'dart:async';

import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import '../ports/i_logger.dart';

/// Keeps the results of a game whose save failed and saves them later,
/// silently (APP-09).
///
/// It is not a decorator: it changes the output type, from the progress to
/// "the progress after the save, or nothing yet". It holds the game's
/// unsaved results in memory (closing the app forgets them) and saves them,
/// oldest first, each time it runs: when a new result arrives and when
/// [savePending] is called, which `main` does every 10 seconds and when the
/// app comes back to the foreground. A save that fails is logged by kind
/// and left pending; this use case never throws, so the move that ended the
/// match completes normally. The save it is given is the game's own,
/// followed by its sync, so a retry that works also reaches the
/// leaderboard. Runs are serialized, so a retry and a new result never
/// drain the list at the same time.
final class RetryingSaveUseCase
    implements IUseCase<GameResult, Optional<Progress>> {
  /// Creates it over [_save], logging each failed save into [_logger].
  RetryingSaveUseCase(this._save, this._logger);

  final IUseCase<GameResult, Progress> _save;
  final ILogger _logger;
  final List<GameResult> _pending = [];
  Future<void> _lastRun = Future<void>.value();

  /// Adds [input] to the unsaved results and saves them all, oldest first.
  /// Gives back the last progress saved, or nothing when a save failed.
  @override
  Future<Optional<Progress>> execute(GameResult input) => _afterLastRun(() {
    _pending.add(input);
    return _drain();
  });

  /// Saves the results still unsaved, oldest first, adding nothing. Gives
  /// back the last progress saved, or nothing when none was pending or a
  /// save failed.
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
    while (_pending.isNotEmpty) {
      try {
        saved = Optional.of(await _save.execute(_pending.first));
      } catch (error) {
        _logger.log(
          'The progress could not be saved yet, it will be retried: '
          '${error.runtimeType}',
        );
        return const Optional.none();
      }
      _pending.removeAt(0);
    }
    return saved;
  }
}
