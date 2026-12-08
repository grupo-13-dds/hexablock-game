import 'package:flutter/widgets.dart';

import 'hand_spots.dart';

/// A gesture the help's pointing hand shows over a match: a drag from the
/// tray to the board, or swipes across the board.
///
/// Strategy pattern: the strategy. `main` gives each game screen the
/// gesture its game is played with, so the help never asks which game it
/// is over (AGENTS.md, rule 2).
abstract interface class IHandGesture {
  /// How long the hand takes to show the gesture once.
  Duration get length;

  /// The hand showing the gesture at [progress], from 0 (it appears) to 1
  /// (it is gone), between [spots].
  Widget moving(Animation<double> progress, HandSpots spots);

  /// The hand standing still on the gesture, for a phone set to reduce
  /// motion, between [spots].
  Widget still(HandSpots spots);
}
