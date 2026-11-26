import 'package:application/use_cases/level_entry.dart';
import 'package:domain/engine/level_id.dart';

/// One level as the level grid draws it: its number, its best stars and
/// whether it can be opened (APP-02).
///
/// The grid's own copy of a `LevelEntry`, so the grid screen names no
/// application type. It keeps the level's id for `main`, which starts the
/// level the player opens with it; the screen only hands the view back.
/// Immutable.
final class LevelView {
  /// Creates the view of [entry].
  LevelView(LevelEntry entry)
    : levelId = entry.levelId,
      number = entry.number,
      stars = entry.stars,
      unlocked = entry.unlocked;

  /// The level's id, which `main` starts the level with; the screen never
  /// reads it.
  final LevelId levelId;

  /// Its place in the level order, from 1.
  final int number;

  /// The best stars earned in it; 0 when it was never completed.
  final int stars;

  /// Whether the player may open it (FIT-16).
  final bool unlocked;
}
