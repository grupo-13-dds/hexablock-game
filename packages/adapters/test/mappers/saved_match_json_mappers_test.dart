import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/geometry/i_axis.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/i_direction.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import '../support/saved_match_support.dart';

/// A direction that belongs to no grid, so the mapper cannot name it.
final class _FakeForeignDirection implements IDirection {
  @override
  ICoord get step => HexDirection.east.step;

  @override
  IAxis get axis => HexDirection.east.axis;

  @override
  bool get alongStep => true;
}

void main() {
  group('LinesSavedMatchJsonMapper', () {
    test('should_write_the_same_json_when_a_read_state_is_written', () {
      // Rule: LIN-13.
      // Arrange
      final match = startedLines(FakeClock());
      for (var i = 0; i < 4; i++) {
        playFirstLinesMove(match);
      }
      final json = linesMapper.stateToJson(match.copyState());

      // Act
      final read = linesMapper.stateFromJson(json);

      // Assert
      expect(linesJson(read), linesJson(match.copyState()));
    });

    test('should_deal_the_same_pieces_when_a_read_state_draws_on', () {
      // Rule: LIN-11, LIN-13.
      // Arrange
      final state = startedLines(FakeClock()).copyState();
      final read = linesMapper.stateFromJson(linesMapper.stateToJson(state));

      // Act
      final next = [for (var i = 0; i < 5; i++) read.random.nextInt(1000)];

      // Assert
      expect(next, [for (var i = 0; i < 5; i++) state.random.nextInt(1000)]);
    });

    test('should_read_the_same_move_when_it_reads_the_move_it_wrote', () {
      // Arrange
      const move = PlacePiece(2, HexCoord(1, -1));

      // Act
      final read = linesMapper.moveFromJson(linesMapper.moveToJson(move));

      // Assert
      expect(read, move);
    });

    test('should_throw_a_format_exception_when_the_json_is_not_a_state', () {
      // Arrange / Act
      void read() => linesMapper.stateFromJson({'board': 'nothing'});

      // Assert
      expect(read, throwsFormatException);
    });
  });

  group('MergeSavedMatchJsonMapper', () {
    test('should_write_the_same_json_when_a_read_state_is_written', () {
      // Rule: MRG-13.
      // Arrange
      final match = startedMerge(FakeClock());
      for (var i = 0; i < 6; i++) {
        playFirstMergeMove(match, from: i);
      }
      final json = mergeMapper.stateToJson(match.copyState());

      // Act
      final read = mergeMapper.stateFromJson(json);

      // Assert
      expect(mergeJson(read), mergeJson(match.copyState()));
    });

    test('should_remember_the_target_when_a_read_state_had_made_it', () {
      // Rule: MRG-08, MRG-13.
      // Arrange: a state whose last turn made the match's first target.
      final state = startedMerge(FakeClock()).copyState()
        ..slid([MergeTile(2048)], madeTarget: true);

      // Act
      final read = mergeMapper.stateFromJson(mergeMapper.stateToJson(state));

      // Assert
      expect([read.targetReached, read.lastTurn.madeTarget], [true, true]);
    });

    test(
      'should_read_the_target_as_not_reached_when_the_state_was_saved_before_the_target_fields',
      () {
        // Rule: MRG-08, MRG-13.
        // Arrange: a state as the format kept it before the target fields.
        final json =
            mergeMapper.stateToJson(startedMerge(FakeClock()).copyState())
              ..remove('madeTarget')
              ..remove('targetReached');

        // Act
        final read = mergeMapper.stateFromJson(json);

        // Assert
        expect([read.targetReached, read.lastTurn.madeTarget], [false, false]);
      },
    );

    test(
      'should_throw_a_format_exception_when_only_one_target_field_is_saved',
      () {
        // Rule: MRG-13.
        // Arrange: a state whose second target field was lost.
        final json = mergeMapper.stateToJson(
          startedMerge(FakeClock()).copyState(),
        )..remove('targetReached');

        // Act
        void read() => mergeMapper.stateFromJson(json);

        // Assert
        expect(read, throwsFormatException);
      },
    );

    test('should_spawn_the_same_tiles_when_a_read_state_draws_on', () {
      // Rule: MRG-11, MRG-13.
      // Arrange
      final state = startedMerge(FakeClock()).copyState();
      final read = mergeMapper.stateFromJson(mergeMapper.stateToJson(state));

      // Act
      final next = [for (var i = 0; i < 5; i++) read.random.nextInt(1000)];

      // Assert
      expect(next, [for (var i = 0; i < 5; i++) state.random.nextInt(1000)]);
    });

    test('should_read_the_same_move_when_it_reads_the_move_it_wrote', () {
      // Arrange
      const move = SlideMove(HexDirection.southWest);

      // Act
      final read = mergeMapper.moveFromJson(mergeMapper.moveToJson(move));

      // Assert
      expect(read.direction, HexDirection.southWest);
    });

    test('should_throw_when_the_move_has_a_direction_off_the_grid', () {
      // Arrange
      final move = SlideMove(_FakeForeignDirection());

      // Act
      void write() => mergeMapper.moveToJson(move);

      // Assert
      expect(write, throwsArgumentError);
    });

    test('should_throw_a_format_exception_when_a_tile_is_off_the_board', () {
      // Arrange
      final json =
          mergeMapper.stateToJson(startedMerge(FakeClock()).copyState())
            ..['board'] = [
              [40, 40, 2],
            ];

      // Act
      void read() => mergeMapper.stateFromJson(json);

      // Assert
      expect(read, throwsFormatException);
    });
  });
}
