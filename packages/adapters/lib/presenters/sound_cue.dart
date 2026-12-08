/// A short sound the match plays, named for what it marks.
///
/// The audio port (`IAudioFacade`) maps each one to a sound file; the
/// adapters name no file.
enum SoundCue {
  /// A piece put on the board.
  place,

  /// One line cleared.
  clear,

  /// More than one line cleared by one move.
  combo,

  /// A new piece or a new tray dealt.
  refill,

  /// Tiles sliding.
  slide,

  /// Equal tiles merged.
  merge,

  /// A new tile.
  spawn,

  /// A request the match refused.
  rejected,

  /// A move undone or redone.
  restore,

  /// The match won.
  victory,

  /// The match lost.
  defeat,

  /// Nothing heard: the cue of a beat that shows a motion with no sound of
  /// its own. Null Object pattern: it plays like any cue, and its file is
  /// silent, so no player asks whether a beat has a sound.
  silence,
}
