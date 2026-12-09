import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'decorative_loop.dart';
import 'neon_hex.dart';

/// Content that comes from the server, with its stand-in while it loads,
/// as the approved design asks: while [loading], blocks shaped like the
/// content ([shape]) pulse slowly; when the content arrives, [child]
/// replaces them with a 300 ms fade.
///
/// The blocks are built with [block] and [hex] in the look's
/// [GameTheme.skeleton] color. They fade to 40 % and back every 1.8
/// seconds, all together. The pulse is a decorative loop: it stands still
/// when the phone asks for less motion or the visual effects are off, and
/// then the content also shows without a fade. A screen reader hears
/// "Loading".
final class Skeleton extends StatelessWidget {
  /// Creates the stand-in [shape] for [child], shown while [loading], in
  /// a pulse that follows [effects].
  const Skeleton({
    super.key,
    required this.effects,
    required this.loading,
    required this.shape,
    required this.child,
  });

  /// Whether the player's visual effects are on, which let the blocks
  /// pulse.
  final ValueListenable<bool> effects;

  /// Whether the content is still on its way.
  final bool loading;

  /// The blocks that stand in for the content.
  final Widget shape;

  /// The content.
  final Widget child;

  /// How long one pulse takes.
  static const Duration pulse = Duration(milliseconds: 1800);

  /// How long the content takes to replace the blocks.
  static const Duration fade = Duration(milliseconds: 300);

  /// The faintest the blocks get, halfway through a pulse.
  static const double _faintest = 0.4;

  /// A rounded block [width] by [height] in [color], as round as [radius].
  static Widget block(
    Color color, {
    double width = double.infinity,
    required double height,
    double radius = 10,
  }) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
    ),
  );

  /// A hexagon [width] wide in [color], standing in for an avatar.
  static Widget hex(Color color, {required double width}) => ClipPath(
    clipper: const _HexClipper(),
    child: Container(
      width: width,
      height: NeonHex.heightOf(width),
      color: color,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: still ? Duration.zero : fade,
      switchInCurve: Curves.easeOut,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, current ?? const SizedBox.shrink()],
      ),
      child: loading
          ? KeyedSubtree(
              key: const Key('skeleton'),
              child: Semantics(
                label: Texts.of(context).loading,
                container: true,
                child: ExcludeSemantics(child: _pulsing(shape)),
              ),
            )
          : KeyedSubtree(key: const Key('loaded'), child: child),
    );
  }

  /// [blocks] fading to [_faintest] and back every [pulse].
  Widget _pulsing(Widget blocks) => DecorativeLoop(
    effects: effects,
    period: pulse,
    builder: (context, progress, running) => AnimatedBuilder(
      animation: progress,
      builder: (context, child) => Opacity(
        opacity: 1 - (1 - _faintest) * (1 - cos(2 * pi * progress.value)) / 2,
        child: child,
      ),
      child: blocks,
    ),
  );
}

/// Clips a block to a pointy-top hexagon.
final class _HexClipper extends CustomClipper<Path> {
  const _HexClipper();

  @override
  Path getClip(Size size) => NeonHex.outline(size);

  @override
  bool shouldReclip(_HexClipper oldClipper) => false;
}
