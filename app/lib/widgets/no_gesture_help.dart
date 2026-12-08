import 'package:flutter/widgets.dart';

import 'i_gesture_help.dart';

/// No gesture help: the match as it is, with no hand over it.
///
/// Null Object pattern: what a game screen built on its own, as in a test,
/// lays over its match, so the screen never asks whether it has a help.
final class NoGestureHelp implements IGestureHelp {
  /// Creates the absent help.
  const NoGestureHelp();

  @override
  Widget over(
    Widget match, {
    required bool active,
    required GlobalKey board,
    required GlobalKey start,
  }) => match;
}
