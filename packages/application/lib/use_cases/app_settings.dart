import 'package:domain/shared/game_id.dart';

/// The player's choices for the whole app, kept on the device.
///
/// Whether the sound is muted (APP-10), which game the home screen
/// features (APP-01), whether the decorative visual effects are on and
/// whether the gesture help shows; the language (APP-11) will join them. Immutable: a change gives a new value.
final class AppSettings {
  /// Creates the settings; the sound is on unless [muted], the home screen
  /// features Lines unless [featured] names another game, the visual
  /// effects are on unless [effects] is false, and the gesture help shows
  /// unless [gestureHelp] is false.
  const AppSettings({
    this.muted = false,
    this.featured = const GameId('lines'),
    this.effects = true,
    this.gestureHelp = true,
  });

  /// Whether every sound and the music are silenced.
  final bool muted;

  /// The game the home screen shows in its big card: the last one the
  /// player picked.
  final GameId featured;

  /// Whether the decorative visual effects are on: the moving floor behind
  /// the screens and the blurred glow of the cells.
  final bool effects;

  /// Whether a pointing hand shows a match's gesture after a while without
  /// input.
  final bool gestureHelp;

  /// These settings with the sound [muted] or not.
  AppSettings withMuted({required bool muted}) => AppSettings(
    muted: muted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
  );

  /// These settings with [featured] in the home screen's big card.
  AppSettings withFeatured({required GameId featured}) => AppSettings(
    muted: muted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
  );

  /// These settings with the visual [effects] on or off.
  AppSettings withEffects({required bool effects}) => AppSettings(
    muted: muted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
  );

  /// These settings with the gesture help on or off.
  AppSettings withGestureHelp({required bool gestureHelp}) => AppSettings(
    muted: muted,
    featured: featured,
    effects: effects,
    gestureHelp: gestureHelp,
  );

  /// A short line for the log, such as
  /// `muted, featuring lines, effects on, gesture help on`.
  @override
  String toString() =>
      '${muted ? 'muted' : 'sound on'}, featuring ${featured.value}, '
      'effects ${effects ? 'on' : 'off'}, '
      'gesture help ${gestureHelp ? 'on' : 'off'}';
}
