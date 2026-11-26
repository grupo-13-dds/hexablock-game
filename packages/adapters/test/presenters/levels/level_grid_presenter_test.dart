import 'package:adapters/presenters/levels/i_level_grid_view.dart';
import 'package:adapters/presenters/levels/level_grid_presenter.dart';
import 'package:adapters/presenters/levels/level_grid_view_model.dart';
import 'package:adapters/repositories/in_memory_progress_repository.dart';
import 'package:application/ports/i_level_catalog.dart';
import 'package:application/use_cases/list_levels_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/level_stars_progress.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

const _game = GameId('fit');

/// Three levels in order, whose content no test reads.
final class _FakeCatalog implements ILevelCatalog<Object> {
  @override
  Future<List<LevelId>> levelIds() async => [
    LevelId('one'),
    LevelId('two'),
    LevelId('three'),
  ];

  @override
  Future<Object> level(LevelId id) async => id;
}

/// Keeps every view model the presenter shows.
final class _FakeView implements ILevelGridView {
  final List<LevelGridViewModel> shown = [];

  @override
  void show(LevelGridViewModel viewModel) => shown.add(viewModel);
}

void main() {
  group('LevelGridPresenter', () {
    test('should_unlock_only_the_first_level_when_nothing_is_won', () async {
      // Rule: FIT-16.
      // Arrange
      final view = _FakeView();
      final presenter = LevelGridPresenter(
        ListLevelsUseCase(_FakeCatalog(), InMemoryProgressRepository()),
        _game,
        view,
      );

      // Act
      await presenter.refresh();

      // Assert
      expect(
        [for (final level in view.shown.last.levels) level.unlocked],
        [true, false, false],
      );
    });

    test(
      'should_show_the_stars_and_unlock_the_next_when_a_level_is_won',
      () async {
        // Rule: FIT-14, FIT-16.
        // Arrange
        final repository = InMemoryProgressRepository();
        await repository.save(
          _game,
          Progress().record(
            GameResult(
              2,
              true,
              const Duration(seconds: 20),
              levelId: LevelId('one'),
            ),
            const LevelStarsProgress(),
          ),
        );
        final view = _FakeView();
        final presenter = LevelGridPresenter(
          ListLevelsUseCase(_FakeCatalog(), repository),
          _game,
          view,
        );

        // Act
        await presenter.refresh();

        // Assert
        expect(
          [
            for (final level in view.shown.last.levels)
              [level.number, level.stars, level.unlocked],
          ],
          [
            [1, 2, true],
            [2, 0, true],
            [3, 0, false],
          ],
        );
      },
    );
  });
}
