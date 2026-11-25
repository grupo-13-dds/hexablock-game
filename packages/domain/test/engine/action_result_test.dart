import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/i_match_end_listener.dart';
import 'package:test/test.dart';

/// Keeps every result it is told a match ended with.
final class _FakeMatchEndListener implements IMatchEndListener {
  final List<GameResult> results = [];

  @override
  void onMatchEnded(GameResult result) => results.add(result);
}

void main() {
  group('ActionResult', () {
    test('should_report_its_result_when_the_action_ended_the_match', () {
      // Rule: APP-09.
      // Arrange
      const won = GameResult(120, true, Duration(seconds: 30));
      final listener = _FakeMatchEndListener();

      // Act
      ActionResult.ended(won).reportEndingTo(listener);

      // Assert
      expect(listener.results, [same(won)]);
    });

    test('should_be_accepted_when_the_action_ended_the_match', () {
      // Rule: APP-09.
      // Arrange
      const lost = GameResult(40, false, Duration.zero);

      // Act
      final result = ActionResult.ended(lost);

      // Assert
      expect([result.accepted, result.reason], [true, 'accepted']);
    });

    test('should_report_nothing_when_the_action_was_accepted', () {
      // Rule: APP-09.
      // Arrange
      final listener = _FakeMatchEndListener();

      // Act
      const ActionResult.accepted().reportEndingTo(listener);

      // Assert
      expect(listener.results, isEmpty);
    });

    test('should_report_nothing_when_the_action_was_rejected', () {
      // Rule: APP-09.
      // Arrange
      final listener = _FakeMatchEndListener();

      // Act
      const ActionResult.rejected('play not allowed').reportEndingTo(listener);

      // Assert
      expect(listener.results, isEmpty);
    });
  });
}
