import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'i_cell_style.dart';

/// Draws each cell in [rich] while the visual effects are on and in
/// [plain] while they are off.
///
/// Proxy pattern: it stands in for the look's cell style and picks, at
/// each paint, the one the player's setting asks for, so the setting turns
/// the blurred glow on or off at once and no painter or screen changes.
/// Two proxies over the same three parts are equal, so a painter given a
/// new one does not repaint for that alone.
final class EffectsCellStyle implements ICellStyle {
  /// Creates the proxy reading [effects], drawing in [rich] or [plain].
  const EffectsCellStyle({
    required this.effects,
    required this.rich,
    required this.plain,
  });

  /// Whether the visual effects are on.
  final ValueListenable<bool> effects;

  /// The style drawn while the effects are on.
  final ICellStyle rich;

  /// The style drawn while the effects are off.
  final ICellStyle plain;

  @override
  void paintCell(Canvas canvas, Path outline, Color color) =>
      (effects.value ? rich : plain).paintCell(canvas, outline, color);

  @override
  bool operator ==(Object other) =>
      other is EffectsCellStyle &&
      other.effects == effects &&
      other.rich == rich &&
      other.plain == plain;

  @override
  int get hashCode => Object.hash(effects, rich, plain);
}
