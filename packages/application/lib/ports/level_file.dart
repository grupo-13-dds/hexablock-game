/// One version of a level-based game's levels: the level records, as the
/// JSON text agreed with the backend (Q-4), and the [revision] they were
/// published at (FIT-18).
///
/// The application compares revisions and passes the records on without
/// reading them: reading a level record is the adapters' job
/// (`JsonLevelCatalog`), so the records stay text here. Immutable.
final class LevelFile {
  /// Creates the levels [records] at [revision].
  const LevelFile(this.revision, this.records);

  /// The revision the levels were published at: the backend's
  /// `latestRevision`, or for the file bundled with the app the highest
  /// `revision` among its records. A later version has a higher one.
  final int revision;

  /// The level records, a JSON list of the backend's level envelopes.
  final String records;

  /// Whether these levels were published after [other].
  bool isNewerThan(LevelFile other) => revision > other.revision;

  @override
  String toString() => 'LevelFile(revision $revision)';
}
