import 'package:flutter/widgets.dart';

/// What lays the gesture help over a match: a pointing hand that shows the
/// game's gesture after a while without input.
///
/// A game screen gets it from `main` and lays it over its match; the
/// screen says where its board and its tray are, and whether the match is
/// being played.
abstract interface class IGestureHelp {
  /// [match] with the help over it, showing only while [active]; the hand
  /// goes between the widgets keyed [board] and [start] (the tray, or the
  /// board again for a gesture that stays on it).
  Widget over(
    Widget match, {
    required bool active,
    required GlobalKey board,
    required GlobalKey start,
  });
}
