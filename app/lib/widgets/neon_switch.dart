import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// An on/off switch of the neon design, as the `Ajustes` board draws it: a
/// 58 by 34 pill, mint when on and violet when off, whose white knob
/// slides across with a little overshoot.
///
/// A tap turns it over and tells [onChanged]; a switch that is not
/// [enabled] is faded and ignores taps. Its touch area is 48 pixels tall,
/// as a finger needs. On a phone set to reduce motion, the knob jumps.
final class NeonSwitch extends StatelessWidget {
  /// Creates the switch showing [value] in [look], telling [onChanged]
  /// when tapped, faded and still unless [enabled].
  const NeonSwitch({
    super.key,
    required this.value,
    required this.look,
    required this.onChanged,
    this.enabled = true,
  });

  /// Whether it is on.
  final bool value;

  /// The colors it is drawn in.
  final GameTheme look;

  /// What a tap does, given the new value.
  final ValueChanged<bool> onChanged;

  /// Whether it can be tapped.
  final bool enabled;

  /// The design's knob motion: fast, with a small overshoot.
  static const Curve _slide = Cubic(0.3, 1.4, 0.5, 1);

  @override
  Widget build(BuildContext context) {
    final length = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    return Semantics(
      toggled: value,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged(!value) : null,
        child: SizedBox(
          width: 58,
          height: 48,
          child: Center(
            child: Opacity(
              opacity: enabled ? 1 : 0.4,
              child: AnimatedContainer(
                duration: length,
                width: 58,
                height: 34,
                decoration: BoxDecoration(
                  color: value ? look.accent : look.cellEdge,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: AnimatedAlign(
                  duration: length,
                  curve: _slide,
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const SizedBox.square(dimension: 26),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
