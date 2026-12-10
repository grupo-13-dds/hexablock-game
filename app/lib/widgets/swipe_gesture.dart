import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'hand_spots.dart';
import 'i_hand_gesture.dart';
import 'pointing_hand.dart';
import '../theme/effects_scope.dart';

/// The hand swiping across the board, as the approved design's `Merge`
/// board shows it: over a dimmed board, it swipes from the middle three
/// times (right, up-left and down-left), each swipe leaving a mint trail,
/// with [caption]'s text at the board's foot.
///
/// Strategy pattern: a concrete strategy of [IHandGesture].
final class SwipeGesture implements IHandGesture {
  /// Creates the swipes in [look], captioned by [caption].
  const SwipeGesture({required this.look, required this.caption});

  /// The colors it is drawn in.
  final GameTheme look;

  /// Picks the caption from the texts of the shown language.
  final String Function(AppLocalizations texts) caption;

  /// The design's curve for each stroke.
  static const Curve _stroke = Cubic(0.45, 0, 0.3, 1);

  /// The three swipes, as the design draws them: each one's angle on the
  /// screen, and when it goes out, reaches its end and is back, as shares
  /// of the [length].
  static const List<_Swipe> _swipes = [
    _Swipe(degrees: 0, out: 0.06, end: 0.24, back: 0.32),
    _Swipe(degrees: 240, out: 0.32, end: 0.52, back: 0.60),
    _Swipe(degrees: 120, out: 0.60, end: 0.80, back: 1),
  ];

  @override
  Duration get length => const Duration(milliseconds: 3200);

  @override
  Widget moving(Animation<double> progress, HandSpots spots) => AnimatedBuilder(
    animation: progress,
    builder: (context, _) => _at(progress.value, spots),
  );

  @override
  Widget still(HandSpots spots) => _drawn(
    spots,
    veil: 1,
    opacity: 1,
    point: spots.board.center,
    scale: 1,
    tap: 0,
    trails: [for (final swipe in _swipes) _Trail(swipe, 1, 0.8)],
  );

  /// How far a swipe goes: as far as the design's, or a quarter of a
  /// smaller board.
  double _reach(HandSpots spots) => min(84, spots.board.shortestSide * 0.26);

  Widget _at(double t, HandSpots spots) {
    final reach = _reach(spots);
    var point = spots.board.center;
    for (final swipe in _swipes) {
      final away = t < swipe.end
          ? _stroke.transform(_between(t, swipe.out, swipe.end))
          : 1 - _stroke.transform(_between(t, swipe.end, swipe.back));
      if (t >= swipe.out && t < swipe.back) {
        point += swipe.direction * reach * away;
      }
    }
    return _drawn(
      spots,
      // The dimmed board fades in in 300 ms and out with the hand.
      veil: min(_between(t, 0, 0.094), 1 - _between(t, 0.92, 1)),
      opacity: min(_between(t, 0, 0.06), 1 - _between(t, 0.92, 1)),
      point: point,
      scale: 1.15 - 0.15 * _between(t, 0, 0.06),
      tap: _between(t, 0, 0.12),
      trails: [
        for (final swipe in _swipes)
          _Trail(
            swipe,
            Curves.easeOut.transform(_between(t, swipe.out, swipe.end)),
            t < swipe.end
                ? 0.9 * _between(t, swipe.out, swipe.end)
                : 0.9 * (1 - _between(t, swipe.end, swipe.end + 0.08)),
          ),
      ],
    );
  }

  Widget _drawn(
    HandSpots spots, {
    required double veil,
    required double opacity,
    required Offset point,
    required double scale,
    required double tap,
    required List<_Trail> trails,
  }) {
    final board = spots.board;
    final reach = _reach(spots);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fromRect(
          rect: board,
          child: Opacity(
            opacity: veil,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: look.board.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
        for (final trail in trails)
          Positioned(
            left: board.center.dx,
            top: board.center.dy - 3,
            child: Opacity(
              opacity: trail.opacity,
              child: Transform.rotate(
                angle: trail.swipe.degrees * pi / 180,
                alignment: Alignment.centerLeft,
                child: _trail(reach * trail.length),
              ),
            ),
          ),
        Positioned(
          left: board.left,
          width: board.width,
          top: board.bottom - 46,
          child: Opacity(
            opacity: veil,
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
  }

  /// A mint trail [width] long, fading in from where the swipe started,
  /// glowing while the visual effects are on.
  Widget _trail(double width) =>
      Builder(builder: (context) => _trailBox(context, width));

  Widget _trailBox(BuildContext context, double width) => Container(
    width: width,
    height: 6,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(3),
      gradient: LinearGradient(
        colors: [look.accent.withValues(alpha: 0), look.accent],
      ),
      boxShadow: EffectsScope.glows(context, [
        BoxShadow(color: look.accent, blurRadius: 10),
      ]),
    ),
  );

  /// How far [t] is between [from] and [to], from 0 to 1.
  static double _between(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);
}

/// One of the hand's swipes: its angle on the screen and when it goes
/// [out], reaches its [end] and is [back], as shares of the gesture.
final class _Swipe {
  const _Swipe({
    required this.degrees,
    required this.out,
    required this.end,
    required this.back,
  });

  final double degrees;
  final double out;
  final double end;
  final double back;

  /// One pixel along the swipe.
  Offset get direction =>
      Offset(cos(degrees * pi / 180), sin(degrees * pi / 180));
}

/// The trail a [swipe] leaves: how much of its [length] shows, and how
/// strongly ([opacity]).
final class _Trail {
  const _Trail(this.swipe, this.length, this.opacity);

  final _Swipe swipe;
  final double length;
  final double opacity;
}
