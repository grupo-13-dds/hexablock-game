import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/level_unlock_rule.dart';

import '../i_use_case.dart';
import '../ports/i_level_catalog.dart';
import '../ports/i_progress_repository.dart';
import 'level_entry.dart';

/// Lists a level-based game's levels for its level grid: one entry per
/// level, in the level order, with its number, its best stars and whether it
/// is unlocked (APP-02).
///
/// It joins three things: the catalog's levels in order, the game's saved
/// progress (the stars per level; a level with stars is completed, since
/// stars are earned only by winning, FIT-12), and the domain's
/// `LevelUnlockRule` (FIT-16), which decides the locks. The rule is a game
/// rule, so it lives in the domain and this use case only calls it. Its
/// input is the `GameId` whose progress to read; `main` gives it that game's
/// catalog. It reads only the levels' ids, never the levels themselves, so
/// it takes a catalog of any level type.
final class ListLevelsUseCase implements IUseCase<GameId, List<LevelEntry>> {
  /// Creates the use case over [catalog] and the progress in [repository].
  ListLevelsUseCase(this._catalog, this._repository);

  static const _unlockRule = LevelUnlockRule();

  final ILevelCatalog<Object> _catalog;
  final IProgressRepository _repository;

  @override
  Future<List<LevelEntry>> execute(GameId input) async {
    final levels = await _catalog.levelIds();
    final progress = await _repository.load(input);
    final completed = <LevelId>{
      for (final level in levels)
        if (progress.scoreFor(level) > 0) level,
    };
    final unlocked = _unlockRule.unlocked(levels, completed);
    return [
      for (var position = 0; position < levels.length; position++)
        LevelEntry(
          levelId: levels[position],
          number: position + 1,
          stars: progress.scoreFor(levels[position]),
          unlocked: unlocked.contains(levels[position]),
        ),
    ];
  }
}
