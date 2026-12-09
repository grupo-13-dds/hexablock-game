import 'package:flutter/material.dart';

/// The motion a game screen opens with, from the approved design's `Motion`
/// board ("opening a game"): the screen fades in from a scale of 1.04 in
/// 400 ms, its board grows from 0.9 with a slight overshoot 80 ms later,
/// and the tray or button under it rises 18 pixels 160 ms later.
///
/// It wraps the whole screen and runs once, as soon as the screen is built,
/// with no wait. The parts that move on their own are marked with [board]
/// and [rise], anywhere under it; a part built outside one shows settled. A
/// phone set to reduce motion (`MediaQuery.disableAnimations`) shows the
/// screen settled at once.
final class GameEntrance extends StatefulWidget {
  /// Creates the entrance of the screen [child].
  const GameEntrance({super.key, required this.child});

  /// The screen that enters.
  final Widget child;

  /// How long the whole entrance lasts: the board's 500 ms after its
  /// 80 ms wait.
  static const Duration length = Duration(milliseconds: 580);

  /// [child], the board, growing from 0.9 with a slight overshoot, the
  /// design's `cubic-bezier(.2, 1.25, .4, 1)`.
  static Widget board(Widget child) => _EntrancePart(
    start: _boardDelay,
    end: _boardDelay + 500,
    curve: const Cubic(0.2, 1.25, 0.4, 1),
    motion: (moved, child) => ScaleTransition(
      scale: moved.drive(Tween<double>(begin: 0.9, end: 1)),
      child: child,
    ),
    // A boundary of its own, so the motion moves the part's drawing
    // rather than drawing it again on every frame.
    child: RepaintBoundary(child: child),
  );

  /// [child], the tray or the button under the board, rising 18 pixels.
  static Widget rise(Widget child) => _EntrancePart(
    start: _riseDelay,
    end: _riseDelay + 400,
    curve: _fastStart,
    motion: (moved, child) => AnimatedBuilder(
      animation: moved,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, 18 * (1 - moved.value)),
        child: child,
      ),
      child: child,
    ),
    // A boundary of its own, so the motion moves the part's drawing
    // rather than drawing it again on every frame.
    child: RepaintBoundary(child: child),
  );

  /// The design's fast-start curve, `cubic-bezier(.1, .9, .25, 1)`.
  static const Curve _fastStart = Cubic(0.1, 0.9, 0.25, 1);

  /// When the board and the rising part start, in milliseconds.
  static const int _boardDelay = 80;
  static const int _riseDelay = 160;

  @override
  State<GameEntrance> createState() => _GameEntranceState();
}

final class _GameEntranceState extends State<GameEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: GameEntrance.length,
  );

  late final Animation<double> _screen = _entrance.drive(
    CurveTween(
      curve: const Interval(0, 400 / 580, curve: GameEntrance._fastStart),
    ),
  );

  late final Animation<double> _scale = _screen.drive(
    Tween<double>(begin: 1.04, end: 1),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _EntranceScope(
    entrance: _entrance,
    child: FadeTransition(
      opacity: _screen,
      child: ScaleTransition(
        scale: _scale,
        child: RepaintBoundary(child: widget.child),
      ),
    ),
  );
}

/// Hands the entrance's clock to the parts that move on their own.
final class _EntranceScope extends InheritedWidget {
  const _EntranceScope({required this.entrance, required super.child});

  final Animation<double> entrance;

  @override
  bool updateShouldNotify(_EntranceScope oldWidget) =>
      oldWidget.entrance != entrance;
}

/// A part of the screen that enters on its own, from [start] to [end]
/// milliseconds into the entrance: it fades in while its [motion] runs
/// along [curve].
final class _EntrancePart extends StatelessWidget {
  const _EntrancePart({
    required this.start,
    required this.end,
    required this.curve,
    required this.motion,
    required this.child,
  });

  final int start;
  final int end;
  final Curve curve;
  final Widget Function(Animation<double> moved, Widget child) motion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Built outside an entrance, the part shows settled.
    final entrance = switch (context
        .dependOnInheritedWidgetOfExactType<_EntranceScope>()) {
      final scope? => scope.entrance,
      null => kAlwaysCompleteAnimation,
    };
    final length = GameEntrance.length.inMilliseconds;
    Animation<double> along(Curve curve) => entrance.drive(
      CurveTween(curve: Interval(start / length, end / length, curve: curve)),
    );
    return FadeTransition(
      opacity: along(GameEntrance._fastStart),
      child: motion(along(curve), child),
    );
  }
}
