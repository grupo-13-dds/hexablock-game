import '../engine/level_id.dart';

/// Which levels of a level-based game the player may open (FIT-16).
///
/// The first level is always unlocked. Completing a level, which means
/// winning it, unlocks the next one in the level order: completing level 1
/// unlocks level 2. A completed level stays unlocked too, so a level added
/// before it never locks a level already won. The rule only reads ids: the
/// caller gives it the levels in their order and the ones the player has
/// completed (the levels with saved stars), so it knows nothing about where
/// either comes from.
final class LevelUnlockRule {
  /// Creates the rule.
  const LevelUnlockRule();

  /// The levels of [levelsInOrder] that are unlocked, given the levels the
  /// player has [completed].
  Set<LevelId> unlocked(List<LevelId> levelsInOrder, Set<LevelId> completed) {
    final unlocked = <LevelId>{};
    for (var position = 0; position < levelsInOrder.length; position++) {
      final isFirst = position == 0;
      final isCompleted = completed.contains(levelsInOrder[position]);
      if (isFirst ||
          isCompleted ||
          completed.contains(levelsInOrder[position - 1])) {
        unlocked.add(levelsInOrder[position]);
      }
    }
    return unlocked;
  }
}
