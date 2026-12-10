import 'package:adapters/presenters/levels/level_grid_presenter.dart';
import 'package:adapters/repositories/in_memory_progress_repository.dart';
import 'package:application/ports/i_level_catalog.dart';
import 'package:application/use_cases/list_levels_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/screens/level_grid_screen.dart';
import 'package:hexablock/theme/game_theme.dart';

/// [count] levels in order, three unless told, whose content no test
/// reads: `one`, `two`, `three`, then `level-4` and on.
final class _FakeCatalog implements ILevelCatalog<Object> {
  _FakeCatalog([this.count = 3]);

  final int count;

  @override
  Future<List<LevelId>> levelIds() async => [
    for (var number = 1; number <= count; number++) _idOf(number),
  ];

  @override
  Future<Object> level(LevelId id) async => id;
}

/// The id of level [number] in the fake catalog.
LevelId _idOf(int number) => LevelId(switch (number) {
  1 => 'one',
  2 => 'two',
  3 => 'three',
  _ => 'level-$number',
});

/// The look with its effects off, so the floor stands still and
/// `pumpAndSettle` ends.
final GameTheme _still = GameTheme.neonArcade.withEffects(ValueNotifier(false));

/// A progress where level one was won with [stars] stars.
Future<InMemoryProgressRepository> _wonFirstLevel(int stars) async {
  final progress = InMemoryProgressRepository();
  await progress.save(
    const GameId('fit'),
    Progress(
      bests: {
        LevelId('one'): GameResult(
          stars,
          true,
          const Duration(seconds: 40),
          levelId: LevelId('one'),
        ),
      },
    ),
  );
  return progress;
}

/// Opens the grid of [count] levels over [progress]; a level opens a page
/// naming it, whose "Win" button calls the grid's next-level action.
Future<void> _openGrid(
  WidgetTester tester,
  InMemoryProgressRepository progress, {
  int count = 3,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: LevelGridScreen(
        look: _still,
        title: 'Hexa Fit',
        presenterFor: (view) => LevelGridPresenter(
          ListLevelsUseCase(_FakeCatalog(count), progress),
          const GameId('fit'),
          view,
        ),
        levelScreen: (level, nextLabel, onNext) => Scaffold(
          body: Column(
            children: [
              Text('Playing ${level.levelId.value}'),
              TextButton(onPressed: onNext, child: Text('Win: $nextLabel')),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('LevelGridScreen', () {
    testWidgets('should_lock_every_level_but_the_first_when_nothing_is_won', (
      tester,
    ) async {
      // Rule: FIT-16.
      // Arrange
      // Act
      await _openGrid(tester, InMemoryProgressRepository());

      // Assert
      expect(
        [
          find.byKey(const Key('level-1')).evaluate().length,
          find.byIcon(Icons.lock).evaluate().length,
        ],
        [1, 2],
      );
    });

    testWidgets('should_show_the_best_stars_when_a_level_is_won', (
      tester,
    ) async {
      // Rule: APP-02.
      // Arrange
      final progress = await _wonFirstLevel(2);

      // Act
      await _openGrid(tester, progress);

      // Assert
      expect(
        [
          find.bySemanticsLabel('Level 1, 2 stars').evaluate().length,
          find.text('2/9').evaluate().length,
          find.text('1 of 3 completed').evaluate().length,
        ],
        [1, 1, 1],
      );
    });

    testWidgets('should_mark_the_next_level_when_the_level_before_is_won', (
      tester,
    ) async {
      // Rule: FIT-16.
      // Arrange
      final progress = await _wonFirstLevel(3);

      // Act
      await _openGrid(tester, progress);

      // Assert
      expect(find.bySemanticsLabel('Level 2, next'), findsOneWidget);
    });

    testWidgets('should_open_the_level_when_an_unlocked_level_is_tapped', (
      tester,
    ) async {
      // Arrange
      await _openGrid(tester, InMemoryProgressRepository());

      // Act
      await tester.tap(find.byKey(const Key('level-1')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Playing one'), findsOneWidget);
    });

    testWidgets('should_stay_on_the_grid_when_a_locked_level_is_tapped', (
      tester,
    ) async {
      // Rule: FIT-16.
      // Arrange
      await _openGrid(tester, InMemoryProgressRepository());

      // Act
      await tester.tap(find.byKey(const Key('level-2')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Playing two'), findsNothing);
    });

    testWidgets('should_open_the_next_level_when_next_level_is_chosen', (
      tester,
    ) async {
      // Arrange
      await _openGrid(tester, InMemoryProgressRepository());
      await tester.tap(find.byKey(const Key('level-1')));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('Win: Next level'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Playing two'), findsOneWidget);
    });

    testWidgets('should_show_no_page_arrows_when_there_are_fifteen_levels', (
      tester,
    ) async {
      // Rule: APP-02.
      // Arrange
      // Act
      await _openGrid(tester, InMemoryProgressRepository(), count: 15);

      // Assert
      expect(
        [
          find.byKey(const Key('level-15')).evaluate().length,
          find.byKey(const Key('previous-levels')).evaluate().length,
          find.byKey(const Key('next-levels')).evaluate().length,
        ],
        [1, 0, 0],
      );
    });

    testWidgets(
      'should_slide_to_the_next_fifteen_when_the_right_arrow_is_pressed',
      (tester) async {
        // Rule: APP-02.
        // Arrange
        await _openGrid(tester, InMemoryProgressRepository(), count: 20);
        final before = find.byKey(const Key('level-16')).evaluate().length;

        // Act
        await tester.ensureVisible(find.byKey(const Key('next-levels')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('next-levels')));
        await tester.pumpAndSettle();

        // Assert
        expect(
          [
            before,
            find.byKey(const Key('level-16')).evaluate().length,
            find.byKey(const Key('level-1')).evaluate().length,
          ],
          [0, 1, 0],
        );
      },
    );

    testWidgets('should_open_on_the_next_levels_page_when_fifteen_are_won', (
      tester,
    ) async {
      // Rule: APP-02.
      // Arrange
      final progress = InMemoryProgressRepository();
      await progress.save(
        const GameId('fit'),
        Progress(
          bests: {
            for (var number = 1; number <= 15; number++)
              _idOf(number): GameResult(
                1,
                true,
                const Duration(seconds: 40),
                levelId: _idOf(number),
              ),
          },
        ),
      );

      // Act
      await _openGrid(tester, progress, count: 20);

      // Assert
      final sixteen = tester.widget<Semantics>(
        find
            .ancestor(
              of: find.byKey(const Key('level-16')),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(sixteen.properties.label, 'Level 16, next');
    });
  });
}
