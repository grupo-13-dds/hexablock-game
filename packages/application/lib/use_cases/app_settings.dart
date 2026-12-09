import 'package:domain/shared/game_id.dart';

/// The player's choices for the whole app, kept on the device.
///
/// Whether the music and the sound effects are muted, each on its own
/// (APP-10), which game the home screen features (APP-01), whether the
/// decorative visual effects are on and whether the gesture help shows;
/// the language (APP-11) will join them. Immutable: a change gives a new
/// value.
final class AppSettings {
  /// Creates the settings; the music plays unless [musicMuted] and the
  /// sound effects unless [soundsMuted], the home screen features Lines
  /// unless [featured] names another game, the visual effects are on
  /// unless [effects] is false, and the gesture help shows unless
  /// [gestureHelp] is false.
  const AppSettings({
    this.musicMuted = false,
    this.soundsMuted = false,
    this.featured = const GameId('lines'),
    this.effects = true,
    this.gestureHelp = true,
  });

  /// Whether the music is silenced.
  final bool musicMuted;

  /// Whether the short sounds of the games and the menus are silenced.
  final bool soundsMuted;

  /// The game the home screen shows in its big card: the last one the
  /// player picked.
  final GameId featured;

  /// Whether the decorative visual effects are on: the moving floor and
  /// loops, and every blurred glow and shadow.
  final bool effects;

  /// Whether a pointing hand shows a match's gesture after a while without
  /// input.
  final bool gestureHelp;

  /// These settings with the music [muted] or not.
  AppSettings withMusicMuted({required bool muted}) => AppSettings(
    musicMuted: muted,
    soundsMuted: soundsMuted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
  );

  /// These settings with the sound effects [muted] or not.
  AppSettings withSoundsMuted({required bool muted}) => AppSettings(
    musicMuted: musicMuted,
    soundsMuted: muted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
  );

  /// These settings with [featured] in the home screen's big card.
  AppSettings withFeatured({required GameId featured}) => AppSettings(
    musicMuted: musicMuted,
    soundsMuted: soundsMuted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
  );

  /// These settings with the visual [effects] on or off.
  AppSettings withEffects({required bool effects}) => AppSettings(
    musicMuted: musicMuted,
    soundsMuted: soundsMuted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
  );

  /// These settings with the gesture help on or off.
  AppSettings withGestureHelp({required bool gestureHelp}) => AppSettings(
    musicMuted: musicMuted,
    soundsMuted: soundsMuted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
  );

  /// A short line for the log, such as
  /// `music muted, sounds on, featuring lines, effects on, gesture help on`.
  @override
  String toString() =>
      'music ${musicMuted ? 'muted' : 'on'}, '
      'sounds ${soundsMuted ? 'muted' : 'on'}, featuring ${featured.value}, '
      'effects ${effects ? 'on' : 'off'}, '
      'gesture help ${gestureHelp ? 'on' : 'off'}';
}
