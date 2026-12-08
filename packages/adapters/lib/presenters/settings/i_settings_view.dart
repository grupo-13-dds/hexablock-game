import 'settings_view_model.dart';

/// What shows the app's settings: the settings screen.
///
/// The port `SettingsPresenter` speaks to, so the adapters name no widget.
abstract interface class ISettingsView {
  /// Shows [viewModel].
  void show(SettingsViewModel viewModel);
}
