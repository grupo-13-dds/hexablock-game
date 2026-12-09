import 'package:application/use_cases/app_language.dart';

/// What the settings screen shows: whether the music and the sound effects
/// are muted, whether the visual effects are on, whether the gesture help
/// shows and the language of the texts.
///
/// Immutable data, ready to draw.
final class SettingsViewModel {
  /// Creates the view model, the music [musicMuted] or not, the sound
  /// effects [soundsMuted] or not, the visual
  /// [effects] and the [gestureHelp] on or off.
  const SettingsViewModel({
    required this.musicMuted,
    required this.soundsMuted,
    required this.effects,
    required this.gestureHelp,
    required this.language,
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

  /// The language of the app's texts (APP-11).
  final AppLanguage language;
}
