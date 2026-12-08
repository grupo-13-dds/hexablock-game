import 'package:adapters/presenters/settings/i_effects_switch.dart';
import 'package:flutter/foundation.dart';

/// The app's side of the visual effects setting: what the settings
/// presenter applies, kept where the look and the screens can listen.
///
/// `main` creates it on with the kept setting, gives [effects] to the look
/// and the switch to the settings presenter, so turning the effects off in
/// the pop-up changes the cells and the floor at once.
final class EffectsSwitch implements IEffectsSwitch {
  /// Creates the switch, the effects [on] to start with.
  EffectsSwitch({required bool on}) : _on = ValueNotifier(on);

  final ValueNotifier<bool> _on;

  /// Whether the visual effects are on, telling its listeners each change.
  ValueListenable<bool> get effects => _on;

  @override
  void apply({required bool on}) => _on.value = on;
}
