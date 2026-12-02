/// The player's choices for the whole app, kept on the device.
///
/// Today only whether the sound is muted (APP-10); the language (APP-11)
/// will join it. Immutable: a change gives a new value.
final class AppSettings {
  /// Creates the settings; the sound is on unless [muted].
  const AppSettings({this.muted = false});

  /// Whether every sound and the music are silenced.
  final bool muted;

  /// These settings with the sound [muted] or not.
  AppSettings withMuted({required bool muted}) => AppSettings(muted: muted);

  /// A short line for the log: `muted` or `sound on`.
  @override
  String toString() => muted ? 'muted' : 'sound on';
}
