import 'package:domain/contracts/i_clock.dart';

/// The real clock of a match: the time since it was created, read from
/// Dart's `Stopwatch`.
///
/// Adapter pattern: the adapter. `Stopwatch` is the adaptee and the domain's
/// [IClock] the target, so the domain measures time without reading the
/// system clock (AGENTS.md, rule 4). A stopwatch never goes back, even when
/// the phone's date and time change, so a match's playing time stays right.
final class StopwatchClock implements IClock {
  /// Creates a clock that starts counting now.
  StopwatchClock() : _stopwatch = Stopwatch()..start();

  final Stopwatch _stopwatch;

  /// The time since this clock was created.
  @override
  Duration now() => _stopwatch.elapsed;
}
