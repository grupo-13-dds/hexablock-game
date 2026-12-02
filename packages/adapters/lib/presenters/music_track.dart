/// One piece of background music, named by the file it plays.
///
/// Value Object pattern: `main` names one per context (the menus, each
/// game) and gives each screen its own, so no code switches on the game
/// to pick music (AGENTS.md, rule 2). Immutable.
final class MusicTrack {
  /// Creates the track named [name], the file's name without its folder or
  /// extension.
  const MusicTrack(this.name);

  /// The track's name.
  final String name;

  @override
  bool operator ==(Object other) => other is MusicTrack && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
