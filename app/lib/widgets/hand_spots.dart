import 'package:flutter/widgets.dart';

/// Where a gesture help draws its hand, measured in the help's own box:
/// the [board] and the box the gesture [start]s in.
///
/// A drag starts in the tray and ends on the board; a swipe starts and
/// ends on the board, so its screen gives the board for both.
final class HandSpots {
  /// Creates the spots of the [board] and of the gesture's [start].
  const HandSpots({required this.board, required this.start});

  /// The board, where the gesture ends.
  final Rect board;

  /// Where the gesture starts: the tray for a drag, the board for a swipe.
  final Rect start;
}
