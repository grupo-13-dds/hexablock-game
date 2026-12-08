import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// A square icon button of the neon design, 48 by 48 pixels, with a dark
/// edge under it that it sinks onto while pressed.
final class HexIconButton extends StatefulWidget {
  /// Creates the button showing [icon], read as [tooltip], drawn in
  /// [look], that runs [onPressed].
  const HexIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.look,
    required this.onPressed,
  });

  /// What the button shows.
  final Widget icon;

  /// What it does, for a long press and the screen reader.
  final String tooltip;

  /// The colors it is drawn in.
  final GameTheme look;

  /// What a press does.
  final VoidCallback onPressed;

  @override
  State<HexIconButton> createState() => _HexIconButtonState();
}

final class _HexIconButtonState extends State<HexIconButton> {
  static const double _edge = 4;

  bool _pressed = false;

  void _press(bool pressed) {
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final edge = _pressed ? 1.0 : _edge;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        child: GestureDetector(
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            width: 48,
            height: 48,
            margin: EdgeInsets.only(top: _edge - edge, bottom: edge),
            decoration: BoxDecoration(
              color: widget.look.board,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: widget.look.cellEdge),
              boxShadow: [
                BoxShadow(color: Colors.black, offset: Offset(0, edge)),
              ],
            ),
            child: Center(child: widget.icon),
          ),
        ),
      ),
    );
  }
}
