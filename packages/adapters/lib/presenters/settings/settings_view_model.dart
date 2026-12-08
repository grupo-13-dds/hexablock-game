/// What the settings pop-up shows: whether the sound is muted and whether
/// the visual effects are on.
///
/// Immutable data, ready to draw; the language (APP-11) will join it.
final class SettingsViewModel {
  /// Creates the view model, the sound [muted] or not, the visual
  /// [effects] on or off.
  const SettingsViewModel({required this.muted, required this.effects});

  /// Whether the sound and the music are silenced.
  final bool muted;

  /// Whether the decorative visual effects are on.
  final bool effects;
}
