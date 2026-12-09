import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'hand_spots.dart';
import 'i_hand_gesture.dart';
import 'pointing_hand.dart';

/// The hand dragging a piece from the tray onto the board, as the approved
/// design's `Lines` and `Fit` boards show it: it appears on the tray's
/// first piece, presses it (a ring pulses at the fingertip), carries it to
/// the board, rests there and fades, with [caption]'s text above the tray.
///
/// Strategy pattern: a concrete strategy of [IHandGesture].
final class DragGesture implements IHandGesture {
  /// Creates the drag in [look], captioned by [caption].
  const DragGesture({required this.look, required this.caption});

  /// The colors it is drawn in.
  final GameTheme look;

  /// Picks the caption from the texts of the shown language.
  final String Function(AppLocalizations texts) caption;

  /// The design's curve for the hand's travel.
  static const Curve _travel = Cubic(0.45, 0, 0.3, 1);

  /// The design's 9-second loop shows the hand for its last 36 %.
  @override
  Duration get length => const Duration(milliseconds: 3240);

  @override
  Widget moving(Animation<double> progress, HandSpots spots) => AnimatedBuilder(
    animation: progress,
    builder: (context, _) => _at(progress.value, spots),
  );

  @override
  Widget still(HandSpots spots) =>
      _drawn(spots, point: _from(spots), opacity: 1, scale: 1, tap: 0);

  /// The gesture at [t] of its [length], with the design's steps: it
  /// fades in and presses (to 0.22), travels (to 0.72), rests (to 0.86)
  /// and fades out.
  Widget _at(double t, HandSpots spots) {
    final from = _from(spots);
    final travelled = _travel.transform(_between(t, 0.222, 0.722));
    return _drawn(
      spots,
      point: from + (_to(spots) - from) * travelled,
      opacity: t < 0.111 ? _between(t, 0, 0.111) : 1 - _between(t, 0.861, 1),
      scale: t < 0.111
          ? 1 - 0.1 * _between(t, 0, 0.111)
          : 0.9 + 0.1 * _between(t, 0.111, 0.222),
      tap: _between(t, 0.083, 0.389),
    );
  }

  /// The first piece of the tray: a sixth of the way along it, halfway
  /// down.
  Offset _from(HandSpots spots) =>
      Offset(spots.start.left + spots.start.width / 6, spots.start.center.dy);

  Offset _to(HandSpots spots) => spots.board.center;

  Widget _drawn(
    HandSpots spots, {
    required Offset point,
    required double opacity,
    required double scale,
    required double tap,
  }) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: 0,
        right: 0,
        top: spots.start.top - 40,
        child: Opacity(
          opacity: opacity,
          child: Center(
            child: Builder(
              builder: (context) =>
                  PointingHand.caption(caption(Texts.of(context)), look),
            ),
          ),
        ),
      ),
      Positioned(
        left: point.dx - PointingHand.fingertip.dx,
        top: point.dy - PointingHand.fingertip.dy,
        child: Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: PointingHand(look: look, tap: tap),
          ),
        ),
      ),
    ],
  );

  /// How far [t] is between [from] and [to], from 0 to 1.
  static double _between(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);
}
