/// What the settings screen shows: whether the music and the sound effects
/// are muted, whether the
/// visual effects are on and whether the gesture help shows.
///
/// Immutable data, ready to draw; the language (APP-11) will join it.
final class SettingsViewModel {
  /// Creates the view model, the music [musicMuted] or not, the sound
  /// effects [soundsMuted] or not, the visual
  /// [effects] and the [gestureHelp] on or off.
  const SettingsViewModel({
    required this.musicMuted,
    required this.soundsMuted,
    required this.effects,
    required this.gestureHelp,
  });

  /// Whether the music is silenced.
  final bool musicMuted;

  /// Whether the short sounds are silenced.
  final bool soundsMuted;

  /// Whether the decorative visual effects are on.
  final bool effects;

  /// Whether a pointing hand shows a match's gesture after a while without
  /// input.
  final bool gestureHelp;
}
