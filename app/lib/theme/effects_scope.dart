import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells every screen under it whether the player's visual effects are on,
/// and rebuilds the widgets that asked when the setting changes.
///
/// Observer pattern, through Flutter's `InheritedNotifier`: `HexaBlockApp`
/// puts it over every route with the look's `effects`, so the glows and
/// blurred shadows of a screen left open under the settings screen go out
/// as soon as the switch turns. A widget built outside it, as in a test or
/// on the cold-start splash before the setting is read, sees the effects
/// on, as the default look has them.
final class EffectsScope extends InheritedNotifier<ValueListenable<bool>> {
  /// Creates the scope over [child], telling it what [effects] says.
  const EffectsScope({
    super.key,
    required ValueListenable<bool> effects,
    required super.child,
  }) : super(notifier: effects);

  /// Whether the visual effects are on for [context]'s widget, which is
  /// rebuilt when they turn on or off.
  static bool isOn(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<EffectsScope>()
          ?.notifier
          ?.value ??
      true;

  /// [glows], the blurred shadows of a text or a box, while the visual
  /// effects are on for [context]'s widget; none while they are off.
  static List<TGlow> glows<TGlow>(BuildContext context, List<TGlow> glows) =>
      isOn(context) ? glows : const [];
}
