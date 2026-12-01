import 'package:domain/engine/states/match_phase.dart';
import 'package:test/test.dart';

void main() {
  group('MatchPhase.canContinue', () {
    test('should_not_continue_when_the_match_was_won', () {
      // Rule: MRG-14.
      // Arrange
      const phase = MatchPhase.victory;

      // Act
      final canContinue = phase.canContinue;

      // Assert
      expect(canContinue, isFalse);
    });

    test('should_continue_when_the_match_was_lost', () {
      // Rule: LIN-14, MRG-14.
      // Arrange
      const phase = MatchPhase.gameOver;

      // Act
      final canContinue = phase.canContinue;

      // Assert
      expect(canContinue, isTrue);
    });

    test('should_continue_when_the_match_is_not_over', () {
      // Rule: LIN-13, MRG-13.
      // Arrange
      const phases = [
        MatchPhase.menu,
        MatchPhase.playing,
        MatchPhase.paused,
        MatchPhase.resolving,
      ];

      // Act
      final continuing = phases.where((phase) => phase.canContinue);

      // Assert
      expect(continuing, phases);
    });
  });
}
