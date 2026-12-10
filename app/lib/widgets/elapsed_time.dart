import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/texts.dart';

/// A match's playing time as "Time: m:ss", ticking every second while the
/// match is played.
///
/// Shared by the Lines, Merge and Fit screens: each passes the time its
/// last view model showed, whether the match is being played, and how to
/// read the time again; the widget knows no game. Between two moves it
/// asks [read] every second, so the clock ticks; a paused, won or lost
/// match's time does not move, and a time that cannot be read leaves the
/// clock as it was.
final class ElapsedTime extends StatefulWidget {
  /// Creates the clock showing [shown], read again with [read] every second
  /// while [running].
  const ElapsedTime({
    super.key,
    required this.shown,
    required this.running,
    required this.read,
    this.wording = ElapsedTime.labelled,
    this.style = const TextStyle(),
  });

  /// Words the time in the shown language: [labelled] ("Time: 1:05"),
  /// or [bare] under a label of its own.
  final String Function(AppLocalizations texts, String time) wording;

  /// The time after its label, as in "Time: 1:05".
  static String labelled(AppLocalizations texts, String time) =>
      texts.timeOf(time);

  /// The time alone, for a clock under a label of its own.
  static String bare(AppLocalizations texts, String time) => time;

  /// The text's style, laid over the theme's `titleMedium`.
  final TextStyle style;

  /// The playing time the last view model showed.
  final Duration shown;

  /// Whether the match is being played, so its time moves.
  final bool running;

  /// Reads the match's playing time now.
  final Future<Duration> Function() read;

  /// [elapsed] as minutes and seconds: "1:05".
  static String text(Duration elapsed) =>
      '${elapsed.inMinutes}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  State<ElapsedTime> createState() => _ElapsedTimeState();
}

final class _ElapsedTimeState extends State<ElapsedTime> {
  late Duration _time = widget.shown;

  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(ElapsedTime oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new view model puts its time back, a restarted match's included: a
    // restart passes through a phase that is not running, so a restart
    // that shows the same time as before is put back too.
    if (widget.shown != oldWidget.shown ||
        widget.running != oldWidget.running) {
      _time = widget.shown;
      _shownAt++;
    }
  }

  /// Counts the times a view model put its time back, so a read that was
  /// running meanwhile is dropped instead of showing an older time.
  int _shownAt = 0;

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  Future<void> _tick() async {
    if (!widget.running) return;
    final asked = _shownAt;
    final Duration elapsed;
    try {
      elapsed = await widget.read();
    } on Object {
      return;
    }
    // The match may have closed, been paused, ended or shown a new time
    // while the time was read; then the clock keeps what it shows.
    if (mounted && widget.running && asked == _shownAt) {
      setState(() => _time = elapsed);
    }
  }

  @override
  Widget build(BuildContext context) => Text(
    widget.wording(Texts.of(context), ElapsedTime.text(_time)),
    key: const Key('time'),
    style: const TextStyle()
        .merge(Theme.of(context).textTheme.titleMedium)
        .merge(widget.style),
  );
}
