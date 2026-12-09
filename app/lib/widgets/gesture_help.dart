import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'hand_spots.dart';
import 'i_gesture_help.dart';
import 'i_hand_gesture.dart';

/// The gesture help of the approved design: after [idle] without a touch
/// on the match, a skin-colored pointing hand shows the game's [gesture]
/// once, then waits for the next [idle].
///
/// Any touch hides the hand and starts the wait again. It shows only while
/// the match is played and while [on], the player's setting, is true; on a
/// phone set to reduce motion, the hand stands still on the gesture for as
/// long as it would have moved. `main` builds one per game with that
/// game's gesture.
final class GestureHelp implements IGestureHelp {
  /// Creates the help showing [gesture] after [idle] without input, while
  /// [on].
  const GestureHelp({
    required this.gesture,
    required this.on,
    this.idle = defaultIdle,
  });

  /// How long the match waits without input before the hand shows: the
  /// design's `Merge` board waits 6 seconds, and its `Lines` and `Fit`
  /// boards show the hand after nearly as long.
  static const Duration defaultIdle = Duration(seconds: 6);

  /// The gesture the hand shows.
  final IHandGesture gesture;

  /// The player's setting: whether the help shows.
  final ValueListenable<bool> on;

  /// How long the match waits without input before the hand shows.
  final Duration idle;

  @override
  Widget over(
    Widget match, {
    required bool active,
    required GlobalKey board,
    required GlobalKey start,
  }) => _HelpLayer(
    help: this,
    active: active,
    board: board,
    start: start,
    child: match,
  );
}

/// The match with the hand over it, timing the wait and the hand.
final class _HelpLayer extends StatefulWidget {
  const _HelpLayer({
    required this.help,
    required this.active,
    required this.board,
    required this.start,
    required this.child,
  });

  final GestureHelp help;
  final bool active;
  final GlobalKey board;
  final GlobalKey start;
  final Widget child;

  @override
  State<_HelpLayer> createState() => _HelpLayerState();
}

final class _HelpLayerState extends State<_HelpLayer>
    with SingleTickerProviderStateMixin {
  /// Runs the hand once. It keeps its length on a phone set to reduce
  /// motion, where it only times how long the still hand stays.
  late final AnimationController _hand = AnimationController(
    vsync: this,
    duration: widget.help.gesture.length,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_ended);

  /// The wait before the hand shows; a cancelled timer while none runs.
  Timer _wait = _noWait();

  /// The hand as it shows now: where it is, or hidden.
  _IHand _shown = const _NoHand();

  bool _reduceMotion = false;

  /// The pointers on the match now: while any is down, as when the player
  /// holds a piece to think, no wait runs and no hand shows.
  final Set<int> _fingersDown = {};

  static Timer _noWait() => Timer(Duration.zero, () {})..cancel();

  @override
  void initState() {
    super.initState();
    widget.help.on.addListener(_follow);
    _follow();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(_HelpLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.help.on != widget.help.on) {
      oldWidget.help.on.removeListener(_follow);
      widget.help.on.addListener(_follow);
    }
    if (oldWidget.active != widget.active ||
        oldWidget.help.on != widget.help.on) {
      _follow();
    }
  }

  @override
  void dispose() {
    _wait.cancel();
    widget.help.on.removeListener(_follow);
    _hand.dispose();
    super.dispose();
  }

  bool get _allowed => widget.active && widget.help.on.value;

  /// Waits for the hand while the help is allowed and the hand is hidden;
  /// hides the hand and stops waiting while it is not allowed.
  void _follow() {
    if (!_allowed) {
      _wait.cancel();
      _hide();
      return;
    }
    if (_fingersDown.isNotEmpty) {
      _wait.cancel();
      return;
    }
    if (!_wait.isActive && !_hand.isAnimating) _restartWait();
  }

  void _restartWait() {
    _wait.cancel();
    _wait = Timer(widget.help.idle, _appear);
  }

  /// Shows the hand where the board and the start are now; a match not
  /// laid out yet waits again.
  void _appear() {
    if (!mounted || !_allowed) return;
    final hand = _measured();
    if (!hand.shows) {
      _restartWait();
      return;
    }
    setState(() => _shown = hand);
    _hand.forward(from: 0);
  }

  /// The hand between the board and the start, measured in this layer's
  /// box once all three are laid out; no hand before.
  _IHand _measured() {
    final layer = context.findRenderObject();
    final board = widget.board.currentContext?.findRenderObject();
    final start = widget.start.currentContext?.findRenderObject();
    if (layer == null || board == null || start == null) {
      return const _NoHand();
    }
    if (!layer.attached || !board.attached || !start.attached) {
      return const _NoHand();
    }
    Rect inLayer(RenderObject box) =>
        MatrixUtils.transformRect(box.getTransformTo(layer), box.paintBounds);
    return _HandAt(HandSpots(board: inLayer(board), start: inLayer(start)));
  }

  void _ended(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _hide();
    _follow();
  }

  void _hide() {
    _hand.stop();
    if (!mounted || !_shown.shows) return;
    setState(() => _shown = const _NoHand());
  }

  /// A touch anywhere on the match hides the hand; the wait starts again
  /// only once the last finger lifts (see [_lifted]).
  void _touched(PointerDownEvent event) {
    _fingersDown.add(event.pointer);
    _hide();
    _wait.cancel();
    _follow();
  }

  /// A finger lifted or a touch cancelled: once none is left, the whole
  /// wait starts again.
  void _lifted(PointerEvent event) {
    _fingersDown.remove(event.pointer);
    _follow();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: _touched,
    onPointerUp: _lifted,
    onPointerCancel: _lifted,
    child: Stack(
      children: [
        widget.child,
        _shown.drawn(widget.help.gesture, _hand, reduceMotion: _reduceMotion),
      ],
    ),
  );
}

/// The hand over the match, as it shows now.
///
/// State pattern: the layer holds a hidden hand or a hand at its spots,
/// and draws whichever it holds without asking which.
abstract interface class _IHand {
  /// Whether a hand shows.
  bool get shows;

  /// What is laid over the match: [gesture] at [progress], or standing
  /// still when [reduceMotion].
  Widget drawn(
    IHandGesture gesture,
    Animation<double> progress, {
    required bool reduceMotion,
  });
}

/// No hand: nothing over the match.
final class _NoHand implements _IHand {
  const _NoHand();

  @override
  bool get shows => false;

  @override
  Widget drawn(
    IHandGesture gesture,
    Animation<double> progress, {
    required bool reduceMotion,
  }) => const SizedBox.shrink();
}

/// The hand between its [_spots], over the whole match and letting every
/// touch through.
final class _HandAt implements _IHand {
  const _HandAt(this._spots);

  final HandSpots _spots;

  @override
  bool get shows => true;

  @override
  Widget drawn(
    IHandGesture gesture,
    Animation<double> progress, {
    required bool reduceMotion,
  }) => Positioned.fill(
    child: IgnorePointer(
      child: KeyedSubtree(
        key: const Key('hand'),
        child: reduceMotion
            ? gesture.still(_spots)
            : gesture.moving(progress, _spots),
      ),
    ),
  );
}
