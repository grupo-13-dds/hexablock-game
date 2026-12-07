import 'package:domain/board/board.dart';
import 'package:domain/engine/no_random.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/merge_tile_source.dart';
import 'package:test/test.dart';

import '../../support/fake_repeating_piece_source.dart';
import '../../support/test_shapes.dart';
import 'merge_test_support.dart';

/// An empty hexagonal board of [radius].
Board<MergeTile> _board(int radius) =>
    Board<MergeTile>(TestShapes.hexagon(radius), const HexGeometry());

/// A source that only deals 2s.
FakeRepeatingPieceSource<MergeTile> _twos() =>
    FakeRepeatingPieceSource(MergeTile(2));

void main() {
  group('MergeState.initial', () {
    test('should_place_the_starting_tiles_on_empty_cells_when_it_starts', () {
      // Rule: MRG-06.
      // Arrange: one cell is already taken.
      final board = _board(2)..place(HexCoord.origin, MergeTile(8));

      // Act
      final state = MergeState.initial(
        board: board,
        pieces: _twos(),
        random: SeededRandom(4),
        startingTiles: 2,
      );

      // Assert: the placed tile stays and two 2s land elsewhere.
      expect(state.board.cellCount, 3);
      expect(state.board.at(HexCoord.origin), MergeTile(8));
      expect(state.score, 0);
    });

    test('should_start_from_the_same_board_when_the_seed_is_the_same', () {
      // Rule: MRG-11.
      // Arrange
      MergeState start(int seed) => MergeState.initial(
        board: _board(2),
        pieces: MergeTileSource(),
        random: SeededRandom(seed),
        startingTiles: 2,
      );

      // Act
      final first = numbersOn(start(12).board);
      final second = numbersOn(start(12).board);

      // Assert
      expect(first, hasLength(2));
      expect(first, second);
    });

    test('should_refuse_to_start_when_the_tiles_exceed_the_empty_cells', () {
      // Arrange: radius 1 has seven cells.
      MergeState start() => MergeState.initial(
        board: _board(1),
        pieces: _twos(),
        random: SeededRandom(1),
        startingTiles: 8,
      );

      // Act / Assert
      expect(start, throwsArgumentError);
    });

    test('should_fill_the_board_when_the_tiles_equal_the_empty_cells', () {
      // Arrange / Act
      final state = MergeState.initial(
        board: _board(1),
        pieces: _twos(),
        random: SeededRandom(1),
        startingTiles: 7,
      );

      // Assert
      expect(state.board.cellCount, 7);
    });

    test('should_fill_the_first_cells_when_the_generator_never_draws', () {
      // Arrange: with the absent generator every choice is the first one.
      final first = _board(1).emptyCoords.first;

      // Act
      final state = MergeState.initial(
        board: _board(1),
        pieces: _twos(),
        random: const NoRandom(),
        startingTiles: 1,
      );

      // Assert
      expect(numbersOn(state.board), {first: 2});
    });
  });

  group('MergeState', () {
    test('should_spawn_the_same_tiles_when_a_copy_draws_like_the_original', () {
      // Rule: MRG-10, MRG-11.
      // Arrange: a copy of the state is also a copy of what comes next.
      final state = MergeState(
        board: _board(2),
        pieces: MergeTileSource(),
        random: SeededRandom(9),
      );
      final copy = state.clone();
      List<int> draw(MergeState from) => [
        for (var i = 0; i < 5; i++) from.pieces.next(from.random).value,
      ];

      // Act
      final fromCopy = draw(copy);
      final fromOriginal = draw(state);

      // Assert
      expect(fromCopy, fromOriginal);
    });
  });

  group('MergeState', () {
    test('should_record_the_merged_tiles_when_the_board_slid', () {
      // Rule: MRG-07.
      // Arrange
      final state = stateOf({});

      // Act
      state.slid([MergeTile(4), MergeTile(8)]);

      // Assert
      expect(state.lastTurn.merged, [MergeTile(4), MergeTile(8)]);
    });

    test('should_keep_the_target_reached_when_a_later_slide_makes_none', () {
      // Rule: MRG-08.
      // Arrange
      final state = stateOf({})..slid([MergeTile(2048)], madeTarget: true);

      // Act
      state.slid([MergeTile(4)]);

      // Assert
      expect(state.targetReached, isTrue);
    });

    test(
      'should_bring_the_target_back_as_it_stood_when_a_copy_is_restored',
      () {
        // Rule: MRG-08, MRG-10.
        // Arrange: the copy is taken before the slide that makes the target.
        final state = stateOf({});
        final before = state.clone();

        // Act
        state.slid([MergeTile(2048)], madeTarget: true);

        // Assert
        expect([before.targetReached, state.targetReached], [false, true]);
      },
    );

    test('should_add_the_points_to_the_score_when_points_are_added', () {
      // Rule: MRG-07.
      // Arrange
      final state = stateOf({})..addPoints(4);

      // Act
      state.addPoints(8);

      // Assert
      expect(state.score, 12);
    });

    test('should_start_with_no_merges_when_it_is_created', () {
      // Rule: MRG-07.
      // Arrange
      final state = stateOf({});

      // Act
      final merged = state.lastTurn.merged;

      // Assert
      expect(merged, isEmpty);
    });

    test('should_refuse_the_points_when_they_are_negative', () {
      // Rule: MRG-07.
      // Arrange
      final state = stateOf({});

      // Act
      void add() => state.addPoints(-1);

      // Assert
      expect(add, throwsArgumentError);
    });
  });
}
