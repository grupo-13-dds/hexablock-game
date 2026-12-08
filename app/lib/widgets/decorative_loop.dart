import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// A decoration that moves in a loop, such as the victory's turning rays
/// or its falling confetti: it runs only while the look's visual effects
/// are on and the device lets apps animate.
///
/// [builder] gets the loop's progress, from 0 to 1 every [period], and
/// whether it runs; a stopped loop stands at 0, so a decoration can show
/// still or hide.
final class DecorativeLoop extends StatefulWidget {
  /// Creates the loop of [period] in [look], drawn by [builder].
  const DecorativeLoop({
    super.key,
    required this.look,
    required this.period,
    required this.builder,
  });

  /// The look whose effects setting turns the loop on and off.
  final GameTheme look;

  /// How long one turn of the loop takes.
  final Duration period;

  /// Draws the decoration at the loop's progress; `running` says whether
  /// the loop moves.
  final Widget Function(
    BuildContext context,
    Animation<double> progress,
    bool running,
  )
  builder;

  @override
  State<DecorativeLoop> createState() => _DecorativeLoopState();
}

final class _DecorativeLoopState extends State<DecorativeLoop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  bool _stillByDevice = false;

  @override
  void initState() {
    super.initState();
    widget.look.effects.addListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stillByDevice = MediaQuery.disableAnimationsOf(context);
    _follow();
  }

  @override
  void didUpdateWidget(DecorativeLoop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.look.effects != widget.look.effects) {
      oldWidget.look.effects.removeListener(_follow);
      widget.look.effects.addListener(_follow);
      _follow();
    }
  }

  bool get _running => widget.look.effects.value && !_stillByDevice;

  /// Runs the loop while the effects are on and the device allows it, and
  /// stands it at its start otherwise.
  void _follow() {
    if (_running) {
      if (!_loop.isAnimating) _loop.repeat();
    } else {
      _loop
        ..stop()
        ..value = 0;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.look.effects.removeListener(_follow);
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _loop, _running);
}
