/// What the settings screen shows: whether the sound is muted, whether the
/// visual effects are on and whether the gesture help shows.
///
/// Immutable data, ready to draw; the language (APP-11) will join it.
final class SettingsViewModel {
  /// Creates the view model, the sound [muted] or not, the visual
  /// [effects] and the [gestureHelp] on or off.
  const SettingsViewModel({
    required this.muted,
    required this.effects,
    required this.gestureHelp,
  });

  /// Whether the sound and the music are silenced.
  final bool muted;

  /// Whether the decorative visual effects are on.
  final bool effects;

  /// Whether a pointing hand shows a match's gesture after a while without
  /// input.
  final bool gestureHelp;
}
