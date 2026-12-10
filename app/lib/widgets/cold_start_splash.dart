import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'decorative_loop.dart';
import 'neon_floor.dart';
import 'neon_hex.dart';

/// The splash shown while the app starts, as the design's `Arranque` board
/// draws it: the logo's three hexagons drop in one after another, the name
/// fades in under them and faint hexagons float behind; then the logo
/// breathes. The splash stays at least as long as the entrance and 1.5 s
/// more, counted while [app] is being set up, so a slow setup adds nothing
/// to it. Once both are over, the logo grows and the splash fades out
/// while the app fades in.
///
/// `main` shows it once, when the app's process starts, around the setup
/// it runs; coming back to the app from the background never shows it
/// again. Its loops follow the look's visual effects and stop when the
/// device asks for less motion; the splash still stays its minimum, and
/// the hand-over then only fades.
final class ColdStartSplash extends StatefulWidget {
  /// Creates the splash in [look] over the [app] `main` is setting up.
  const ColdStartSplash({super.key, required this.look, required this.app});

  /// The colors and fonts it is drawn in.
  final GameTheme look;

  /// The app, once `main` has set it up.
  final Future<Widget> app;

  @override
  State<ColdStartSplash> createState() => _ColdStartSplashState();
}

/// Where the hand-over from the splash to the app stands.
enum _Stage {
  /// The app is still being set up: only the splash shows.
  loading,

  /// The splash fades out while the app fades in.
  handingOver,

  /// Only the app shows.
  done,
}

final class _ColdStartSplashState extends State<ColdStartSplash>
    with TickerProviderStateMixin {
  /// The hexagons drop 90 ms apart, each in 420 ms, and the name fades in
  /// from 300 ms to 650 ms.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: _entranceLength,
  );

  /// The splash fades out in 400 ms while the logo grows for 450 ms; the
  /// app fades in from 120 ms and settles at 620 ms.
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  /// The app's opacity as it fades in.
  late final Animation<double> _appShown = _exit.drive(
    CurveTween(
      curve: const Interval(120 / 620, 520 / 620, curve: Curves.easeOut),
    ),
  );

  /// The app's scale as it settles from a little smaller.
  late final Animation<double> _appSettled = _exit.drive(
    Tween<double>(
      begin: 0.97,
      end: 1,
    ).chain(CurveTween(curve: const Interval(120 / 620, 1, curve: _fastStart))),
  );

  /// The splash's opacity as it fades out.
  late final Animation<double> _splashShown = _exit.drive(
    Tween<double>(begin: 1, end: 0).chain(
      CurveTween(curve: const Interval(0, 400 / 620, curve: Curves.easeIn)),
    ),
  );

  /// The splash's scale as it grows a little while leaving.
  late final Animation<double> _splashGrown = _grown(1.06);

  /// The logo's scale as it grows more than the splash while leaving.
  late final Animation<double> _logoGrown = _grown(1.18);

  /// How far each logo hexagon has fallen, and how much it shows: each
  /// starts 90 ms after the one before, falls in 420 ms and shows in
  /// 294 ms.
  late final List<Animation<double>> _falls = [
    for (var index = 0; index < 3; index++)
      _entrance.drive(
        CurveTween(
          curve: Interval(
            index * 90 / 650,
            (index * 90 + 420) / 650,
            curve: _overshoot,
          ),
        ),
      ),
  ];
  late final List<Animation<double>> _shows = [
    for (var index = 0; index < 3; index++)
      _entrance.drive(
        CurveTween(curve: Interval(index * 90 / 650, (index * 90 + 294) / 650)),
      ),
  ];

  /// How far the name has risen and faded in.
  late final Animation<double> _risen = _entrance.drive(
    CurveTween(curve: const Interval(300 / 650, 1, curve: _fastStart)),
  );

  /// The scale of what does not grow or settle, when the device asks for
  /// less motion. The widgets around the app keep their shape either way,
  /// so a change of that setting never rebuilds the app from scratch.
  static const Animation<double> _unscaled = AlwaysStoppedAnimation(1);

  /// Ends [_shortestSplash]; started on the first frame, when the entrance
  /// starts to show.
  Timer? _shortestSplashTimer;
  final Completer<void> _shortestSplashOver = Completer<void>();

  _Stage _stage = _Stage.loading;
  Widget _app = const SizedBox.shrink();
  bool _entranceStarted = false;

  @override
  void initState() {
    super.initState();
    // A setup that fails is not caught here: its error reaches the zone,
    // as it did when `main` awaited the setup itself.
    unawaited(widget.app.then(_handOver));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entranceStarted) return;
    _entranceStarted = true;
    // Counted from the first frame, not from this first build: on a slow
    // device the first frame can come long after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _shortestSplashTimer = Timer(
        _shortestSplash,
        _shortestSplashOver.complete,
      );
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else {
      _entrance.forward();
    }
  }

  /// How long the logo's hexagons and the name take to come in.
  static const Duration _entranceLength = Duration(milliseconds: 650);

  /// How long the logo stays on screen at least, once the entrance has
  /// played.
  static const Duration _hold = Duration(milliseconds: 1500);

  /// The shortest the splash shows before it fades out.
  static final Duration _shortestSplash = _entranceLength + _hold;

  /// Shows [app], which is ready, once the splash has also shown for
  /// [_shortestSplash] and the entrance has played, fading the splash out.
  Future<void> _handOver(Widget app) async {
    await _shortestSplashOver.future;
    if (!mounted) return;
    await _entrance.forward();
    if (!mounted) return;
    setState(() {
      _app = app;
      _stage = _Stage.handingOver;
    });
    await _exit.forward();
    if (!mounted) return;
    setState(() => _stage = _Stage.done);
  }

  @override
  void dispose() {
    _shortestSplashTimer?.cancel();
    _entrance.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_stage != _Stage.loading)
            KeyedSubtree(key: const ValueKey('app'), child: _fadingIn(still)),
          if (_stage != _Stage.done)
            KeyedSubtree(
              key: const Key('splash'),
              // Once the app fades in under it, a tap reaches the app.
              child: IgnorePointer(
                ignoring: _stage == _Stage.handingOver,
                child: _fadingOut(still, _splash(still)),
              ),
            ),
        ],
      ),
    );
  }

  /// The app, fading in and settling from a little smaller; only fading
  /// when [still].
  Widget _fadingIn(bool still) => ScaleTransition(
    scale: still ? _unscaled : _appSettled,
    child: FadeTransition(opacity: _appShown, child: _app),
  );

  /// [splash] fading out and growing a little as the app comes in; only
  /// fading when [still].
  Widget _fadingOut(bool still, Widget splash) => ScaleTransition(
    scale: still ? _unscaled : _splashGrown,
    child: FadeTransition(opacity: _splashShown, child: splash),
  );

  /// A scale from 1 to [end] as the splash leaves.
  Animation<double> _grown(double end) => _exit.drive(
    Tween<double>(
      begin: 1,
      end: end,
    ).chain(CurveTween(curve: const Interval(0, 450 / 620, curve: _leave))),
  );

  Widget _splash(bool still) {
    final look = widget.look;
    final logo = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(scale: still ? _unscaled : _logoGrown, child: _logo()),
        const SizedBox(height: 24),
        _name(),
      ],
    );
    return Semantics(
      label: Texts.of(context).loadingApp,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: look.screen),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Align(
              alignment: Alignment.bottomCenter,
              child: NeonFloor(look: look, opacity: 0.25),
            ),
            _FloatingHexes(look: look),
            // The design centers the logo and name a little above the
            // middle: 56 of 422 dp on its phone.
            Align(alignment: const Alignment(0, -0.133), child: logo),
          ],
        ),
      ),
    );
  }

  /// The three hexagons, one above two, dropping in, with the halo behind
  /// them, all breathing while the app loads.
  Widget _logo() {
    final look = widget.look;
    final colors = [look.accent, look.linesPieces[5], look.linesPieces[0]];
    const spots = [Offset(37, 0), Offset(0, 64), Offset(74, 64)];
    return DecorativeLoop(
      effects: look.effects,
      period: const Duration(milliseconds: 2200),
      builder: (context, progress, _) => AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          // Up and back down once a period, easing at both ends.
          final breath = (1 - cos(2 * pi * progress.value)) / 2;
          return SizedBox(
            width: 148,
            height: 150,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(left: -86, top: -80, child: _halo(breath)),
                Transform.scale(
                  scale: 1 + 0.045 * breath,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Positioned(
                          left: spots[i].dx,
                          top: spots[i].dy,
                          child: _dropping(
                            i,
                            NeonHex(width: 74, color: colors[i], look: look),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// The soft mint and violet light behind the logo, brighter and wider at
  /// the top of each [breath].
  Widget _halo(double breath) => Opacity(
    opacity: 0.6 + 0.4 * breath,
    child: Transform.scale(
      scale: 1 + 0.12 * breath,
      child: Container(
        width: 320,
        height: 320,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              widget.look.accent.withValues(alpha: 0.24),
              widget.look.linesPieces[5].withValues(alpha: 0.13),
              widget.look.linesPieces[5].withValues(alpha: 0),
            ],
            stops: const [0, 0.55, 1],
          ),
        ),
      ),
    ),
  );

  /// The [index]th logo hexagon, falling from above and growing as it
  /// lands, 90 ms after the one before.
  Widget _dropping(int index, Widget hex) {
    final fall = _falls[index];
    final show = _shows[index];
    return AnimatedBuilder(
      animation: _entrance,
      builder: (context, child) => Opacity(
        opacity: show.value,
        child: Transform.translate(
          offset: Offset(0, -46 * (1 - fall.value)),
          child: Transform.scale(scale: 0.55 + 0.45 * fall.value, child: child),
        ),
      ),
      child: hex,
    );
  }

  /// The app's name, rising and fading in after the hexagons.
  Widget _name() {
    final rise = _risen;
    return AnimatedBuilder(
      animation: rise,
      builder: (context, child) => Opacity(
        opacity: rise.value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - rise.value)),
          child: child,
        ),
      ),
      child: Text(
        'HexaBlock',
        style: TextStyle(
          fontFamily: GameTheme.displayFont,
          fontVariations: const [FontVariation.weight(700)],
          fontSize: 46,
          height: 1,
          color: Colors.white,
          decoration: TextDecoration.none,
          shadows: [
            Shadow(
              color: widget.look.linesPieces[5].withValues(alpha: 0.45),
              blurRadius: 16,
            ),
          ],
        ),
      ),
    );
  }

  /// The design's fast start, `cubic-bezier(.1, .9, .25, 1)`.
  static const Curve _fastStart = Cubic(0.1, 0.9, 0.25, 1);

  /// The drop's landing with a slight bounce, `cubic-bezier(.2, 1.35, .4, 1)`.
  static const Curve _overshoot = Cubic(0.2, 1.35, 0.4, 1);

  /// The leaving curve, `cubic-bezier(.4, 0, .6, 1)`.
  static const Curve _leave = Cubic(0.4, 0, 0.6, 1);
}

/// The faint hexagons floating slowly behind the splash's logo, placed as
/// on the design's 390 × 844 phone and spread over the screen it gets.
final class _FloatingHexes extends StatelessWidget {
  const _FloatingHexes({required this.look});

  final GameTheme look;

  /// Long enough that no splash sees the loop start over.
  static const Duration _period = Duration(minutes: 10);

  static const List<_Floater> _floaters = [
    _Floater(
      left: 67,
      top: 444,
      width: 26,
      color: 0,
      opacity: 0.3,
      seconds: 10.9,
      ahead: 0.7,
      lit: false,
    ),
    _Floater(
      left: 288,
      top: 99,
      width: 26,
      color: 1,
      opacity: 0.2,
      seconds: 12.5,
      ahead: 2.1,
    ),
    _Floater(
      left: 25,
      top: 286,
      width: 30,
      color: 2,
      opacity: 0.36,
      seconds: 7.5,
      ahead: 4.2,
    ),
    _Floater(
      left: 104,
      top: 685,
      width: 18,
      color: 3,
      opacity: 0.31,
      seconds: 10.8,
      ahead: 9.5,
      lit: false,
    ),
    _Floater(
      left: 15,
      top: 266,
      width: 30,
      color: 4,
      opacity: 0.24,
      seconds: 7.3,
      ahead: 8.6,
    ),
    _Floater(
      left: 266,
      top: 160,
      width: 22,
      color: 5,
      opacity: 0.33,
      seconds: 10.4,
      ahead: 5.6,
    ),
    _Floater(
      left: 287,
      top: 624,
      width: 18,
      color: 0,
      opacity: 0.3,
      seconds: 10.8,
      ahead: 3.7,
      lit: false,
    ),
    _Floater(
      left: 278,
      top: 101,
      width: 18,
      color: 1,
      opacity: 0.3,
      seconds: 10.7,
      ahead: 5.0,
    ),
    _Floater(
      left: 228,
      top: 639,
      width: 26,
      color: 2,
      opacity: 0.23,
      seconds: 12.5,
      ahead: 3.6,
    ),
    _Floater(
      left: 347,
      top: 289,
      width: 22,
      color: 3,
      opacity: 0.29,
      seconds: 7.5,
      ahead: 3.0,
      lit: false,
    ),
    _Floater(
      left: 219,
      top: 334,
      width: 26,
      color: 4,
      opacity: 0.29,
      seconds: 10.7,
      ahead: 0.7,
    ),
    _Floater(
      left: 165,
      top: 195,
      width: 22,
      color: 5,
      opacity: 0.39,
      seconds: 12.6,
      ahead: 4.2,
    ),
    _Floater(
      left: 275,
      top: 626,
      width: 18,
      color: 0,
      opacity: 0.25,
      seconds: 11.7,
      ahead: 8.2,
      lit: false,
    ),
    _Floater(
      left: 294,
      top: 548,
      width: 26,
      color: 1,
      opacity: 0.36,
      seconds: 10.5,
      ahead: 4.6,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = [
      look.accent,
      look.linesPieces[5],
      look.linesPieces[0],
      look.linesPieces[4],
      look.linesPieces[2],
      look.linesPieces[1],
    ];
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) => DecorativeLoop(
          effects: look.effects,
          period: _period,
          builder: (context, progress, _) => AnimatedBuilder(
            animation: progress,
            builder: (context, _) {
              final seconds = progress.value * _period.inMilliseconds / 1000;
              return Stack(
                children: [
                  for (final floater in _floaters)
                    floater.placed(
                      box.biggest,
                      seconds,
                      NeonHex(
                        width: floater.width,
                        color: floater.lit
                            ? palette[floater.color]
                            : look.emptyCell,
                        look: look,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// One floating hexagon: where it sits on the design's phone, how wide
/// and faint it is, and how its float goes back and forth.
final class _Floater {
  const _Floater({
    required this.left,
    required this.top,
    required this.width,
    required this.color,
    required this.opacity,
    required this.seconds,
    required this.ahead,
    this.lit = true,
  });

  /// Where it sits on the design's 390 × 844 phone.
  final double left;
  final double top;

  /// How wide it is.
  final double width;

  /// Its color's place in the splash's palette, when [lit].
  final int color;

  /// How faint it is.
  final double opacity;

  /// How long one way of its float takes, in seconds.
  final double seconds;

  /// How far into its float it starts, in seconds.
  final double ahead;

  /// Whether it is colored; an unlit one is an empty cell.
  final bool lit;

  /// [hex] at this floater's spot on [screen], [time] seconds into the
  /// float: it drifts 14 dp right and 120 dp up, turning from -20° to 40°,
  /// then back.
  Widget placed(Size screen, double time, Widget hex) {
    final turns = (time + ahead) / seconds;
    final way = turns - turns.floorToDouble();
    final along = Curves.easeInOut.transform(
      turns.floor().isEven ? way : 1 - way,
    );
    return Positioned(
      left: left / 390 * screen.width + 14 * along,
      top: top / 844 * screen.height + 30 - 120 * along,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: (-20 + 60 * along) * pi / 180,
          child: hex,
        ),
      ),
    );
  }
}
