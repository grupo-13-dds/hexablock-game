import 'package:adapters/presenters/settings/i_gesture_help_switch.dart';
import 'package:flutter/foundation.dart';

/// The app's side of the gesture help setting: what the settings presenter
/// applies, kept where the game screens' help can listen.
///
/// `main` creates it with the kept setting, gives [on] to each game's
/// `GestureHelp` and the switch to the settings presenter, so turning the
/// help off on the settings screen holds for every match opened after.
final class GestureHelpSwitch implements IGestureHelpSwitch {
  /// Creates the switch, the help [on] to start with.
  GestureHelpSwitch({required bool on}) : _on = ValueNotifier(on);

  final ValueNotifier<bool> _on;

  /// Whether the gesture help shows, telling its listeners each change.
  ValueListenable<bool> get on => _on;

  @override
  void apply({required bool on}) => _on.value = on;
}
