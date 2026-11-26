import 'package:application/use_cases/level_entry.dart';

/// What the level grid draws: one entry per level, in the level order, with
/// its number, its best stars and whether it is unlocked (APP-02).
///
/// Immutable data: the entries are copied.
final class LevelGridViewModel {
  /// Creates the view model of [levels].
  LevelGridViewModel(List<LevelEntry> levels)
    : levels = List.unmodifiable(levels);

  /// The levels, in the level order: the first is level 1.
  final List<LevelEntry> levels;
}
