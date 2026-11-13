import 'package:domain/engine/no_random.dart';
import 'package:domain/shared/fixed_piece_source.dart';
import 'package:domain/shared/piece_tray.dart';
import 'package:test/test.dart';

import '../support/tag_cell.dart';

void main() {
  group('PieceTray', () {
    test('should_stop_dealing_when_the_source_runs_out', () {
      // Rule: FIT-04.
      // Arrange: a level with two pieces and a tray of three.
      final source = FixedPieceSource<FakeTagCell>([
        const FakeTagCell('a'),
        const FakeTagCell('b'),
      ]);

      // Act
      final tray = PieceTray<FakeTagCell>.dealt(3, source, const NoRandom());

      // Assert
      expect(tray.pieces, [const FakeTagCell('a'), const FakeTagCell('b')]);
    });

    test('should_be_spent_when_every_slot_is_played', () {
      // Rule: LIN-02.
      // Arrange
      final tray = PieceTray<FakeTagCell>([
        const FakeTagCell('a'),
        const FakeTagCell('b'),
      ])..use(0);

      // Act
      final before = tray.isSpent;
      tray.use(1);

      // Assert
      expect(before, isFalse);
      expect(tray.isSpent, isTrue);
    });

    test('should_offer_the_slot_again_when_it_is_refilled', () {
      // Rule: FIT-04.
      // Arrange
      final tray = PieceTray<FakeTagCell>([const FakeTagCell('a')])..use(0);

      // Act
      tray.refill(0, const FakeTagCell('b'));

      // Assert
      expect(tray.isUsed(0), isFalse);
      expect(tray[0], const FakeTagCell('b'));
    });

    test('should_hold_only_its_own_slots_when_asked', () {
      // Arrange
      final tray = PieceTray<FakeTagCell>([const FakeTagCell('a')]);

      // Act
      final held = [tray.holds(-1), tray.holds(0), tray.holds(1)];

      // Assert
      expect(held, [false, true, false]);
    });

    test('should_not_share_the_played_slots_when_cloned', () {
      // Arrange
      final tray = PieceTray<FakeTagCell>([
        const FakeTagCell('a'),
        const FakeTagCell('b'),
      ]);

      // Act
      final copy = tray.clone()..use(1);

      // Assert
      expect(tray.usedSlots, isEmpty);
      expect(copy.usedSlots, {1});
    });
  });
}
