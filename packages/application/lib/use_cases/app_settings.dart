import 'package:domain/shared/game_id.dart';

/// The player's choices for the whole app, kept on the device.
///
/// Whether the sound is muted (APP-10) and which game the home screen
/// features (APP-01); the language (APP-11) will join them. Immutable: a
/// change gives a new value.
final class AppSettings {
  /// Creates the settings; the sound is on unless [muted], and the home
  /// screen features Lines unless [featured] names another game.
  const AppSettings({
    this.muted = false,
    this.featured = const GameId('lines'),
  });

  /// Whether every sound and the music are silenced.
  final bool muted;

  /// The game the home screen shows in its big card: the last one the
  /// player picked.
  final GameId featured;

  /// These settings with the sound [muted] or not.
  AppSettings withMuted({required bool muted}) =>
      AppSettings(muted: muted, featured: featured);

  /// These settings with [featured] in the home screen's big card.
  AppSettings withFeatured({required GameId featured}) =>
      AppSettings(muted: muted, featured: featured);

  /// A short line for the log: `muted` or `sound on`.
  @override
  String toString() =>
      '${muted ? 'muted' : 'sound on'}, featuring ${featured.value}';
}
