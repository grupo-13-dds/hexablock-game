import 'package:adapters/presenters/home/featured_card_view.dart';
import 'package:adapters/presenters/home/high_score_card.dart';
import 'package:adapters/presenters/home/levels_card.dart';
import 'package:application/i_use_case.dart';
import 'package:application/use_cases/level_entry.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';
import '../../support/fake_texts.dart';

void main() {
  group('HighScoreCard', () {
    test('should_show_best_score_then_goal_when_game_was_played', () async {
      // Rule: APP-04.
      // Arrange
      final card = HighScoreCard(
        _FakeProgress(
          Progress(
            bests: {LevelId.none: const GameResult(512, false, Duration.zero)},
          ),
        ),
        const GameId('merge'),
        const FakeFeaturedCardTexts(),
        goal: Optional.of(2048),
      );

      // Act
      final view = await card.read();

      // Assert
      expect(_describe(view), ['Endless', 'Best 512 record', 'Goal 2048']);
    });

    test('should_show_a_best_of_zero_when_game_was_never_played', () async {
      // Rule: APP-04.
      // Arrange
      final card = HighScoreCard(
        _FakeProgress(Progress()),
        const GameId('lines'),
        const FakeFeaturedCardTexts(),
      );

      // Act
      final view = await card.read();

      // Assert
      expect(_describe(view), ['Endless', 'Best 0 record']);
    });
  });

  group('LevelsCard', () {
    test('should_show_next_level_and_stars_when_some_levels_are_won', () async {
      // Rule: APP-02.
      // Arrange
      final card = LevelsCard(
        _FakeLevels([
          _level(1, stars: 3),
          _level(2, stars: 1),
          _level(3),
          _level(4, unlocked: false),
        ]),
        const GameId('fit'),
        const FakeFeaturedCardTexts(),
        maxStars: 3,
      );

      // Act
      final view = await card.read();

      // Assert
      expect(_describe(view), [
        'Next: level 3',
        'Level 3 of 4',
        'Stars ★ 4/12 record',
      ]);
    });

    test('should_say_every_level_won_when_none_is_left', () async {
      // Rule: APP-02.
      // Arrange
      final card = LevelsCard(
        _FakeLevels([_level(1, stars: 2), _level(2, stars: 3)]),
        const GameId('fit'),
        const FakeFeaturedCardTexts(),
        maxStars: 3,
      );

      // Act
      final view = await card.read();

      // Assert
      expect(_describe(view), [
        'Every level won',
        'Level 2 of 2',
        'Stars ★ 5/6 record',
      ]);
    });

    test('should_show_no_stats_when_game_has_no_levels', () async {
      // Rule: APP-02.
      // Arrange
      final card = LevelsCard(
        _FakeLevels(const []),
        const GameId('fit'),
        const FakeFeaturedCardTexts(),
        maxStars: 3,
      );

      // Act
      final view = await card.read();

      // Assert
      expect(_describe(view), ['']);
    });
  });
}

/// The card as lines of text: its status, then each stat.
List<String> _describe(FeaturedCardView view) => [
  view.status,
  for (final stat in view.stats)
    '${stat.label} ${stat.value}${stat.record ? ' record' : ''}',
];

LevelEntry _level(int number, {int stars = 0, bool unlocked = true}) =>
    LevelEntry(
      levelId: LevelId('$number'),
      number: number,
      stars: stars,
      unlocked: unlocked,
    );

/// Gives back the same progress for any game.
final class _FakeProgress implements IUseCase<GameId, Progress> {
  _FakeProgress(this._progress);

  final Progress _progress;

  @override
  Future<Progress> execute(GameId input) async => _progress;
}

/// Gives back the same levels for any game.
final class _FakeLevels implements IUseCase<GameId, List<LevelEntry>> {
  _FakeLevels(this._levels);

  final List<LevelEntry> _levels;

  @override
  Future<List<LevelEntry>> execute(GameId input) async => _levels;
}
