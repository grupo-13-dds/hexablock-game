import 'package:domain/engine/level_id.dart';

/// One level as a level grid shows it: one tile, with its number, its best
/// stars and whether it can be opened (APP-02).
///
/// Immutable data that `ListLevelsUseCase` gives back, one per level.
final class LevelEntry {
  /// Creates the entry.
  const LevelEntry({
    required this.levelId,
    required this.number,
    required this.stars,
    required this.unlocked,
  });

  /// The level's id, to start it with.
  final LevelId levelId;

  /// Its place in the level order, from 1.
  final int number;

  /// The best stars earned in it; 0 when it was never completed.
  final int stars;

  /// Whether the player may open it (FIT-16).
  final bool unlocked;

  /// A short line for the log, such as `level 2: 3 stars` or
  /// `level 5: locked`.
  @override
  String toString() => 'level $number: ${unlocked ? '$stars stars' : 'locked'}';
}
