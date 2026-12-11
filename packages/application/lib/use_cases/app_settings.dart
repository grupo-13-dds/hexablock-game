import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/optional.dart';

import 'app_language.dart';

/// The player's choices for the whole app, kept on the device.
///
/// Whether the music and the sound effects are muted, each on its own
/// (APP-10), which game the home screen features (APP-01), whether the
/// decorative visual effects are on, whether the gesture help shows and
/// the language of the texts (APP-11). Immutable: a change gives a new
/// value.
final class AppSettings {
  /// Creates the settings; the music plays unless [musicMuted] and the sound
  /// effects unless [soundsMuted], the home screen features the game [featured]
  /// names, or the app's first game while it names none, the visual effects are
  /// on unless [effects] is false, the gesture help shows unless [gestureHelp]
  /// is false, and the texts follow the phone's language unless [language] pins
  /// one.
  const AppSettings({
    this.musicMuted = false,
    this.soundsMuted = false,
    this.featured = const Optional<GameId>.none(),
    this.effects = true,
    this.gestureHelp = true,
    this.language = AppLanguage.phone,
  });

  /// Whether the music is silenced.
  final bool musicMuted;

  /// Whether the short sounds of the games and the menus are silenced.
  final bool soundsMuted;

  /// The game the home screen shows in its big card: the last one the
  /// player picked, or none before the first pick, when the home screen
  /// shows the game `main` puts first. Which game that is belongs to the
  /// composition root, so these settings name no game of their own.
  final Optional<GameId> featured;

  /// Whether the decorative visual effects are on: the moving floor and
  /// loops, and every blurred glow and shadow.
  final bool effects;

  /// Whether a pointing hand shows a match's gesture after a while without
  /// input.
  final bool gestureHelp;

  /// The language of the app's texts.
  final AppLanguage language;

  /// These settings with the music [muted] or not.
  AppSettings withMusicMuted({required bool muted}) => AppSettings(
    musicMuted: muted,
    soundsMuted: soundsMuted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
    language: language,
  );

  /// These settings with the sound effects [muted] or not.
  AppSettings withSoundsMuted({required bool muted}) => AppSettings(
    musicMuted: musicMuted,
    soundsMuted: muted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
    language: language,
  );

  /// These settings with [featured] in the home screen's big card.
  AppSettings withFeatured({required GameId featured}) => AppSettings(
    musicMuted: musicMuted,
    soundsMuted: soundsMuted,
    featured: Optional.of(featured),
    effects: effects,
    gestureHelp: gestureHelp,
    language: language,
  );

  /// These settings with the visual [effects] on or off.
  AppSettings withEffects({required bool effects}) => AppSettings(
    musicMuted: musicMuted,
    soundsMuted: soundsMuted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
    language: language,
  );

  /// These settings with the texts in [language].
  AppSettings withLanguage({required AppLanguage language}) => AppSettings(
    musicMuted: musicMuted,
    soundsMuted: soundsMuted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
    language: language,
  );

  /// These settings with the gesture help on or off.
  AppSettings withGestureHelp({required bool gestureHelp}) => AppSettings(
    musicMuted: musicMuted,
    soundsMuted: soundsMuted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
    language: language,
  );

  /// A short line for the log, such as
  /// `music muted, sounds on, featuring lines, effects on, gesture help on,
  /// language phone`; `featuring the first game` before the first pick.
  @override
  String toString() =>
      'music ${musicMuted ? 'muted' : 'on'}, '
      'sounds ${soundsMuted ? 'muted' : 'on'}, '
      'featuring $_featuredName, '
      'effects ${effects ? 'on' : 'off'}, '
      'gesture help ${gestureHelp ? 'on' : 'off'}, '
      'language ${language.name}';

  String get _featuredName =>
      featured.fold(some: (game) => game.value, none: () => 'the first game');
}
