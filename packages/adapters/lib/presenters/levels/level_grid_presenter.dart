import 'package:application/i_use_case.dart';
import 'package:application/use_cases/level_entry.dart';
import 'package:domain/shared/game_id.dart';

import 'i_level_grid_view.dart';
import 'level_grid_view_model.dart';
import 'level_view.dart';

/// Shows the levels of one level-based game on its grid screen: their
/// numbers, best stars and locks.
///
/// It reads them through the list-levels use case `main` gives it (AGENTS.md,
/// rule 9), so the screen never reaches the application layer itself, and
/// it names no game: Fit's grid and Sort's are the same class with another
/// [GameId].
final class LevelGridPresenter {
  /// Creates the presenter that lists [_gameId]'s levels with [_listLevels]
  /// and shows them on [_view].
  LevelGridPresenter(this._listLevels, this._gameId, this._view);

  final IUseCase<GameId, List<LevelEntry>> _listLevels;
  final GameId _gameId;
  final ILevelGridView _view;

  /// Reads the levels again and shows them; called when the grid opens and
  /// each time the player comes back to it, so a level just won shows its
  /// stars and unlocks the next one.
  Future<void> refresh() async => _view.show(
    LevelGridViewModel([
      for (final entry in await _listLevels.execute(_gameId)) LevelView(entry),
    ]),
  );
}
