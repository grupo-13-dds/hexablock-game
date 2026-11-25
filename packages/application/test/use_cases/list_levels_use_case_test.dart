import 'package:application/use_cases/level_entry.dart';
import 'package:application/use_cases/list_levels_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

import '../support/fake_level_catalog.dart';
import '../support/fake_progress_repository.dart';

const _fit = GameId('fit');
final _one = LevelId('fit-01');
final _two = LevelId('fit-02');
final _three = LevelId('fit-03');

/// A catalog of three levels, in the order one, two, three.
FakeLevelCatalog<String> _catalog() =>
    FakeLevelCatalog({_one: 'one', _two: 'two', _three: 'three'});

/// What a tile shows, as one line, so a test compares whole grids.
String _tile(LevelEntry entry) =>
    '${entry.number} ${entry.levelId.value} ${entry.stars}* '
    '${entry.unlocked ? 'open' : 'locked'}';

void main() {
  group('ListLevelsUseCase', () {
    test(
      'should_list_only_level_one_unlocked_when_nothing_is_completed',
      () async {
        // Rule: FIT-16, APP-02.
        // Arrange
        final list = ListLevelsUseCase(_catalog(), FakeProgressRepository());

        // Act
        final entries = await list.execute(_fit);

        // Assert
        expect(entries.map(_tile), [
          '1 fit-01 0* open',
          '2 fit-02 0* locked',
          '3 fit-03 0* locked',
        ]);
      },
    );

    test(
      'should_show_the_stars_and_unlock_the_next_level_when_a_level_is_won',
      () async {
        // Rule: FIT-16, APP-02.
        // Arrange: level 1 won with 2 stars.
        final repository = FakeProgressRepository();
        await repository.save(
          _fit,
          Progress(
            bests: {_one: GameResult(2, true, Duration.zero, levelId: _one)},
          ),
        );
        final list = ListLevelsUseCase(_catalog(), repository);

        // Act
        final entries = await list.execute(_fit);

        // Assert
        expect(entries.map(_tile), [
          '1 fit-01 2* open',
          '2 fit-02 0* open',
          '3 fit-03 0* locked',
        ]);
      },
    );

    test(
      'should_number_the_levels_in_the_catalog_order_when_it_lists_them_out_of_id_order',
      () async {
        // Rule: FIT-16.
        // Arrange: the catalog lists level 3 first.
        final catalog = FakeLevelCatalog({_three: 'three', _one: 'one'});
        final list = ListLevelsUseCase(catalog, FakeProgressRepository());

        // Act
        final entries = await list.execute(_fit);

        // Assert: numbered and unlocked by the catalog's order, not by id.
        expect(entries.map(_tile), ['1 fit-03 0* open', '2 fit-01 0* locked']);
      },
    );
  });
}
