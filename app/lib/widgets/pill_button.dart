import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'i_pill_icon.dart';
import '../theme/effects_scope.dart';

/// A game button of the neon design: a pill with a 3D edge under it that
/// sinks 3 pixels while pressed, like an arcade machine's button.
///
/// The [primary] button is mint with dark text; the other one is violet
/// with a lit rim. A button that is not [enabled] is faded and ignores
/// taps, as a game still being built shows it. An [icon] may stand before
/// or after the label, such as Resume's play sign. It is at least 52
/// pixels tall, above the 48 a finger needs.
final class PillButton extends StatefulWidget {
  /// Creates the button saying [label], drawn in [look], that runs
  /// [onPressed]; mint when [primary], faded and still unless [enabled];
  /// with [icon] beside the label, none by default.
  const PillButton({
    super.key,
    required this.label,
    required this.look,
    required this.onPressed,
    this.primary = true,
    this.enabled = true,
    this.height = 60,
    this.icon = IPillIcon.none,
  });

  /// What the button says.
  final String label;

  /// The colors it is drawn in.
  final GameTheme look;

  /// What a press does.
  final VoidCallback onPressed;

  /// Whether it is the mint button rather than the violet one.
  final bool primary;

  /// Whether it can be pressed.
  final bool enabled;

  /// Its height, the 3D edge left out.
  final double height;

  /// The icon beside the label, and on which side.
  final IPillIcon icon;

  @override
  State<PillButton> createState() => _PillButtonState();
}

final class _PillButtonState extends State<PillButton> {
  /// How far the 3D edge shows while the button is up, and while pressed.
  static const double _edge = 5;
  static const double _pressedEdge = 2;

  bool _pressed = false;

  void _press(bool pressed) {
    if (widget.enabled && pressed != _pressed) {
      setState(() => _pressed = pressed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final edge = _pressed ? _pressedEdge : _edge;
    final shadow = widget.primary ? look.pressShadow : look.board;
    final foreground = widget.primary ? look.board : look.text;
    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(widget.height / 2),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: widget.primary
            ? [
                Color.alphaBlend(
                  Colors.white.withValues(alpha: 0.55),
                  look.accent,
                ),
                look.accent,
                Color.alphaBlend(
                  Colors.black.withValues(alpha: 0.15),
                  look.accent,
                ),
              ]
            : [
                Color.alphaBlend(
                  look.buttonRim.withValues(alpha: 0.25),
                  look.card,
                ),
                look.card,
                look.card,
              ],
        stops: const [0, 0.5, 1],
      ),
      border: widget.primary
          ? null
          : Border.all(color: widget.look.buttonRim, width: 1.5),
      boxShadow: EffectsScope.glows(context, [
        BoxShadow(color: shadow, offset: Offset(0, edge)),
        BoxShadow(
          color: (widget.primary ? look.accent : look.buttonRim).withValues(
            alpha: 0.22,
          ),
          blurRadius: 12,
        ),
      ]),
    );
    return Semantics(
      button: true,
      enabled: widget.enabled,
      child: Opacity(
        opacity: widget.enabled ? 1 : 0.4,
        child: GestureDetector(
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          onTap: widget.enabled ? widget.onPressed : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            height: widget.height,
            margin: EdgeInsets.only(top: _edge - edge, bottom: edge),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: decoration,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: widget.icon.around(
                Flexible(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: GameTheme.displayFont,
                      fontVariations: const [FontVariation.weight(600)],
                      fontSize: 21,
                      color: foreground,
                    ),
                  ),
                ),
                foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
