import 'package:adapters/presenters/phase_view.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:test/test.dart';

void main() {
  group('PhaseView', () {
    test('should_show_each_phase_as_its_screen_needs_when_mapped', () {
      // Rule: ARC-05.
      // Arrange
      const phases = MatchPhase.values;

      // Act
      final shown = {for (final phase in phases) phase: PhaseView.of(phase)};

      // Assert
      expect(shown, {
        MatchPhase.menu: PhaseView.busy,
        MatchPhase.playing: PhaseView.playing,
        MatchPhase.paused: PhaseView.paused,
        MatchPhase.resolving: PhaseView.busy,
        MatchPhase.victory: PhaseView.won,
        MatchPhase.gameOver: PhaseView.lost,
      });
    });
  });
}
