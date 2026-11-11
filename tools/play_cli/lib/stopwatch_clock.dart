// TEMPORARY(cli): see docs/TEMPORARY.md
import 'package:domain/contracts/i_clock.dart';

/// The real clock of the temporary play tool, read from Dart's [Stopwatch].
///
/// The domain never reads the system clock (AGENTS.md, hard rule 4); this
/// outer-layer adapter gives `MatchTimer` real time. Temporary: it is removed
/// with the rest of the play tool.
final class StopwatchClock implements IClock {
  /// Creates a clock that starts counting now.
  StopwatchClock() : _watch = Stopwatch()..start();

  final Stopwatch _watch;

  @override
  Duration now() => _watch.elapsed;
}
