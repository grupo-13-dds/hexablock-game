/// What the settings pop-up shows: whether the sound is muted.
///
/// Immutable data, ready to draw; the language (APP-11) will join it.
final class SettingsViewModel {
  /// Creates the view model, the sound [muted] or not.
  const SettingsViewModel({required this.muted});

  /// Whether the sound and the music are silenced.
  final bool muted;
}
