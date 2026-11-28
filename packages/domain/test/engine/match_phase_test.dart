import 'package:domain/engine/states/match_phase.dart';
import 'package:test/test.dart';

void main() {
  group('MatchPhase.isKept', () {
    test('should_not_keep_the_match_when_it_was_won', () {
      // Rule: MRG-14.
      // Arrange
      const phase = MatchPhase.victory;

      // Act
      final kept = phase.isKept;

      // Assert
      expect(kept, isFalse);
    });

    test('should_keep_the_match_when_it_was_lost', () {
      // Rule: LIN-14, MRG-14.
      // Arrange
      const phase = MatchPhase.gameOver;

      // Act
      final kept = phase.isKept;

      // Assert
      expect(kept, isTrue);
    });

    test('should_keep_the_match_when_it_is_not_over', () {
      // Rule: LIN-13, MRG-13.
      // Arrange
      const phases = [
        MatchPhase.menu,
        MatchPhase.playing,
        MatchPhase.paused,
        MatchPhase.resolving,
      ];

      // Act
      final kept = phases.where((phase) => phase.isKept);

      // Assert
      expect(kept, phases);
    });
  });
}
