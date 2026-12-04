import 'package:flutter/widgets.dart';

/// Pauses a match when the player leaves its screen or the app goes to the
/// background, so a kept match stops its clock and reopens paused (LIN-13,
/// MRG-13), and a Fit level's time never counts time spent away (FIT-11).
///
/// It wraps a match screen's body and calls [onLeave] when the screen goes
/// away (back to the menu) and each time the app is hidden (the home
/// button, another app, the phone locking). A victory or defeat screen
/// opened on top leaves it in place, so it does not pause. The match
/// screens pass their controls' `pause`; the pause is saved like any other
/// action, so closing the app keeps the time the player really played. A
/// pause the match refuses (it is already paused, or over) changes nothing.
final class PauseOnLeave extends StatefulWidget {
  /// Wraps [child], calling [onLeave] when the screen is left or hidden.
  const PauseOnLeave({super.key, required this.onLeave, required this.child});

  /// What leaving does: the match's pause.
  final VoidCallback onLeave;

  /// The screen's body.
  final Widget child;

  @override
  State<PauseOnLeave> createState() => _PauseOnLeaveState();
}

final class _PauseOnLeaveState extends State<PauseOnLeave> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: () => widget.onLeave());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    widget.onLeave();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
