import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// A pop-up over a match: the board darkened behind a veil, and [children]
/// in a column over it, as the design's `Pausa`, `Victoria` and `Derrota`
/// boards lay them out.
///
/// The one frame of the pause, victory and defeat pop-ups, so the end of a
/// match opens over the board the way the pause does, without leaving the
/// screen. A child may be a `Spacer`: the column takes the whole height, so
/// a spacer pushes the buttons down, and a short screen scrolls it rather
/// than overflow. [backdrop] lies between the veil and the column, such as
/// the victory's confetti. A plain veil, not a blur: a backdrop blur over
/// the board re-blurs it on every frame of the screen's opening, and a
/// kept match opens paused or over.
///
/// It opens as the `Motion` board's pause does: the veil fades in (300 ms,
/// ease out), then the column rises 30 pixels and grows from 0.9 with an
/// overshoot (420 ms, 80 ms later). With `MediaQuery.disableAnimations` it
/// shows at once.
final class MatchCard extends StatefulWidget {
  /// Creates the pop-up holding [children], in [look], over a veil as dark
  /// as [veil] (0 to 1), with [backdrop] behind the column.
  const MatchCard({
    super.key,
    required this.children,
    this.look = GameTheme.neonArcade,
    this.veil = 0.62,
    this.backdrop = const SizedBox.shrink(),
  });

  /// What the pop-up shows, top to bottom.
  final List<Widget> children;

  /// The colors it is drawn in.
  final GameTheme look;

  /// How much the veil hides the board, from 0 (not at all) to 1.
  final double veil;

  /// What shows between the veil and the column; nothing by default.
  final Widget backdrop;

  @override
  State<MatchCard> createState() => _MatchCardState();
}

final class _MatchCardState extends State<MatchCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  /// The veil's fade: its first 300 ms.
  late final Animation<double> _veil = CurvedAnimation(
    parent: _open,
    curve: const Interval(0, 0.6, curve: Curves.easeOut),
  );

  /// The column's rise: 420 ms from 80 ms on, overshooting a little.
  late final Animation<double> _rise = CurvedAnimation(
    parent: _open,
    curve: const Interval(0.16, 1, curve: Cubic(0.2, 1.4, 0.4, 1)),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _open.value = 1;
    } else if (_open.isDismissed) {
      _open.forward();
    }
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      FadeTransition(
        opacity: _veil,
        child: ColoredBox(
          color: widget.look.board.withValues(alpha: widget.veil),
        ),
      ),
      widget.backdrop,
      AnimatedBuilder(
        animation: _rise,
        builder: (context, column) => Opacity(
          opacity: _rise.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - _rise.value)),
            child: Transform.scale(
              scale: 0.9 + 0.1 * _rise.value,
              child: column,
            ),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: widget.children,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
