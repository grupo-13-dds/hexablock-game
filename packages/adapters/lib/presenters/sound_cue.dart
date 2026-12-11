/// A short sound the match plays, named by the file it plays.
///
/// Value Object pattern, as `MusicTrack`: the audio port (`IAudioFacade`)
/// plays the file of each cue's name; the adapters name no file. The cues
/// every game shares are declared here; a game's own cues are declared by
/// its choreographer (`LinesChoreographer.place`, `MergeChoreographer.slide`
/// and the others), so a new game adds its sounds without editing this
/// class. Immutable.
final class SoundCue {
  /// Creates the cue named [name], the sound file's name without its folder
  /// or extension.
  const SoundCue(this.name);

  /// The cue's name.
  final String name;

  /// A request the match refused.
  static const rejected = SoundCue('rejected');

  /// A move undone or redone.
  static const restore = SoundCue('restore');

  /// The match won.
  static const victory = SoundCue('victory');

  /// The match lost.
  static const defeat = SoundCue('defeat');

  /// Nothing heard: the cue of a beat that shows a motion with no sound of
  /// its own. Null Object pattern: it plays like any cue, and its file is
  /// silent, so no player asks whether a beat has a sound.
  static const silence = SoundCue('silence');

  @override
  bool operator ==(Object other) => other is SoundCue && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
