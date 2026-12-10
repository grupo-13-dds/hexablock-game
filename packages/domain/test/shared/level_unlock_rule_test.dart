import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/level_unlock_rule.dart';
import 'package:test/test.dart';

final _one = LevelId('fit-01');
final _two = LevelId('fit-02');
final _three = LevelId('fit-03');
final _four = LevelId('fit-04');

/// Four levels, in the level order.
final _levels = [_one, _two, _three, _four];

void main() {
  const rule = LevelUnlockRule();

  group('LevelUnlockRule', () {
    test('should_unlock_only_the_first_level_when_none_is_completed', () {
      // Rule: FIT-16.
      // Arrange
      final completed = <LevelId>{};

      // Act
      final unlocked = rule.unlocked(_levels, completed);

      // Assert
      expect(unlocked, {_one});
    });

    test('should_unlock_the_next_level_when_a_level_is_completed', () {
      // Rule: FIT-16.
      // Arrange: level 1 won.
      final completed = {_one};

      // Act
      final unlocked = rule.unlocked(_levels, completed);

      // Assert: completing level 1 unlocks level 2, and nothing more.
      expect(unlocked, {_one, _two});
    });

    test(
      'should_keep_a_level_locked_when_the_level_before_it_is_not_completed',
      () {
        // Rule: FIT-16.
        // Arrange: levels 1 and 2 won.
        final completed = {_one, _two};

        // Act
        final unlocked = rule.unlocked(_levels, completed);

        // Assert: level 3 is open, level 4 waits for level 3.
        expect(unlocked, {_one, _two, _three});
        expect(unlocked, isNot(contains(_four)));
      },
    );

    test(
      'should_keep_a_completed_level_unlocked_when_the_level_before_it_is_not_completed',
      () {
        // Rule: FIT-16.
        // Arrange: levels 1 and 3 won, level 2 added later before level 3.
        final completed = {_one, _three};

        // Act
        final unlocked = rule.unlocked(_levels, completed);

        // Assert: level 3 stays open, and so does level 4, which it unlocks.
        expect(unlocked, {_one, _two, _three, _four});
      },
    );

    test('should_unlock_nothing_when_there_are_no_levels', () {
      // Rule: FIT-16.
      // Arrange
      final completed = <LevelId>{};

      // Act
      final unlocked = rule.unlocked(const [], completed);

      // Assert
      expect(unlocked, isEmpty);
    });
  });
}
