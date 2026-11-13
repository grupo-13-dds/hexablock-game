import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/board.dart';
import 'package:domain/contracts/i_mergeable.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/shared/weighted_piece_source.dart';
import 'package:domain/variants/merge/merge_rules.dart';
import 'package:domain/variants/merge/merge_scoring.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:domain/variants/merge/tile_spawned.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/tiles_merged.dart';
import 'package:test/test.dart';

import '../../support/test_shapes.dart';
import 'merge_test_support.dart';
import '../../geometry/fake_square_grid.dart';

// Rules protected: the assignment's Hexa Merge rules (section 1.4): slide to
// the edge, equal tiles merge into their double, a new tile after each valid
// move, win on the target, loss when no move changes the board, score is the
// sum of the values produced by the merges.

const _right = SlideMove(HexDirection.east);
const _left = SlideMove(HexDirection.west);

void main() {
  group('MergeRules slide', () {
    for (var i = 0; i < HexDirection.values.length; i++) {
      final direction = HexDirection.values[i];
      test(
        'should_slide_a_tile_to_the_edge_when_sliding_toward_direction_$i',
        () {
          // Rule: MRG-03.
          // Arrange
          final rules = rulesWithTarget();
          final state = stateOf({HexCoord.origin: 2});

          // Act
          final result = rules.takeTurn(state, SlideMove(direction));

          // Assert
          final edge = direction.step.scaled(2);
          expect(result.accepted, isTrue);
          expect(result.state.board.at(edge).value, 2);
          expect(result.state.board.cellCount, 2); // the slid tile + the spawn
        },
      );

      test('should_merge_at_the_edge_when_two_equal_tiles_slide_toward_'
          'direction_$i', () {
        // Rule: MRG-04.
        // Arrange
        final rules = rulesWithTarget();
        final state = stateOf({HexCoord.origin: 2, direction.step: 2});

        // Act
        final result = rules.takeTurn(state, SlideMove(direction));

        // Assert: both tiles meet at the edge as a single 4
        final edge = direction.step.scaled(2);
        expect(result.state.board.at(edge).value, 4);
        expect(result.points, 4);
        final merged = result.events.whereType<TilesMerged<MergeTile>>().single;
        expect(merged.cells, {edge: MergeTile(4)});
      });
    }

    test('should_merge_into_the_edge_cell_when_2_and_2_slide_right', () {
      // Rule: MRG-04.
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({
        const HexCoord(-2, 0): 2,
        const HexCoord(-1, 0): 2,
      });

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert
      expect(result.state.board.at(const HexCoord(2, 0)).value, 4);
      expect(result.state.board.isEmpty(const HexCoord(1, 0)), isTrue);
    });

    test('should_report_the_edge_cell_and_value_when_tiles_merge', () {
      // Rule: MRG-04.
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({
        const HexCoord(-2, 0): 2,
        const HexCoord(-1, 0): 2,
      });

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert
      final merged = result.events.whereType<TilesMerged<MergeTile>>().single;
      expect(merged.cells, {const HexCoord(2, 0): MergeTile(4)});
      expect(result.state.board.at(const HexCoord(2, 0)), MergeTile(4));
    });

    test('should_merge_only_the_leading_pair_when_three_equal_tiles_slide', () {
      // Rule: MRG-04.
      // Arrange: 2 2 2 on (-1,0) (0,0) (1,0); the leading edge is q = 2
      final rules = rulesWithTarget();
      final state = stateOf({
        const HexCoord(-1, 0): 2,
        const HexCoord(0, 0): 2,
        const HexCoord(1, 0): 2,
      });

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert: [2,2,2] from the leading edge -> [4,2]
      expect(result.state.board.at(const HexCoord(2, 0)).value, 4);
      expect(result.state.board.at(const HexCoord(1, 0)).value, 2);
      expect(result.points, 4);
    });

    test('should_merge_the_trailing_pair_when_three_equal_tiles_slide_left', () {
      // Rule: MRG-04.
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({
        const HexCoord(-1, 0): 2,
        const HexCoord(0, 0): 2,
        const HexCoord(1, 0): 2,
      });

      // Act
      final result = rules.takeTurn(state, _left);

      // Assert: the leading edge is now q = -2, so the pair nearest to it merges
      expect(result.state.board.at(const HexCoord(-2, 0)).value, 4);
      expect(result.state.board.at(const HexCoord(-1, 0)).value, 2);
    });

    test('should_make_two_fours_when_four_equal_tiles_slide', () {
      // Rule: MRG-04.
      // Arrange: 2 2 2 2 on q = -2..1
      final rules = rulesWithTarget();
      final state = stateOf({for (var q = -2; q <= 1; q++) HexCoord(q, 0): 2});

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert: [2,2,2,2] -> [4,4], never an 8
      expect(result.state.board.at(const HexCoord(2, 0)).value, 4);
      expect(result.state.board.at(const HexCoord(1, 0)).value, 4);
      expect(result.points, 8);
    });

    test('should_not_merge_a_merged_tile_again_when_it_meets_an_equal_one', () {
      // Rule: MRG-04.
      // Arrange: 2 2 4 from the leading edge
      final rules = rulesWithTarget();
      final state = stateOf({
        const HexCoord(1, 0): 2,
        const HexCoord(0, 0): 2,
        const HexCoord(-1, 0): 4,
      });

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert: 2+2 gives a 4 that leaves the other 4 alone
      expect(result.state.board.at(const HexCoord(2, 0)).value, 4);
      expect(result.state.board.at(const HexCoord(1, 0)).value, 4);
      expect(result.points, 4);
    });

    test('should_slide_every_line_when_the_board_has_several', () {
      // Rule: MRG-03.
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({
        const HexCoord(-2, 0): 2,
        const HexCoord(-1, 0): 2,
        const HexCoord(-2, 1): 4,
        const HexCoord(-1, 1): 4,
      });

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert: row r=0 ends at q=2, row r=1 ends at q=1
      expect(result.state.board.at(const HexCoord(2, 0)).value, 4);
      expect(result.state.board.at(const HexCoord(1, 1)).value, 8);
    });

    test('should_not_change_the_given_state_when_taking_a_turn', () {
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({const HexCoord(-1, 0): 2});

      // Act
      rules.takeTurn(state, _right);

      // Assert
      expect(numbersOn(state.board), {const HexCoord(-1, 0): 2});
      expect(state.score, 0);
    });
  });

  group('MergeRules validation', () {
    test('should_reject_the_move_when_nothing_would_move', () {
      // Rule: MRG-03.
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({const HexCoord(2, 0): 2});

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'nothing moves');
      expect(result.events, isEmpty);
      expect(numbersOn(result.state.board), {const HexCoord(2, 0): 2});
    });

    test('should_accept_the_move_when_a_tile_can_slide', () {
      // Rule: MRG-03.
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({HexCoord.origin: 2});

      // Act
      final validation = rules.validate(state, _right);

      // Assert
      expect(validation.isAccepted, isTrue);
    });
  });

  group('MergeRules spawn', () {
    test('should_spawn_one_tile_in_an_empty_cell_when_the_move_is_valid', () {
      // Rule: MRG-05.
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({const HexCoord(-1, 0): 2});

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert
      final spawned = result.events.whereType<TileSpawned<dynamic>>().single;
      expect(spawned.tile.value, 2);
      expect(result.state.board.at(spawned.at).value, 2);
      expect(result.state.board.cellCount, 2);
    });

    test('should_not_spawn_when_the_move_is_rejected', () {
      // Rule: MRG-05.
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({const HexCoord(2, 0): 2});

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert
      expect(result.events.whereType<TileSpawned<dynamic>>(), isEmpty);
      expect(result.state.board.cellCount, 1);
    });

    test('should_spawn_the_same_tile_when_the_seed_is_the_same', () {
      // Rule: MRG-05, MRG-11.
      // Arrange: two states, each with its own generator seeded by 5.
      final rules = rulesWithTarget();

      // Act
      final first = rules.takeTurn(
        stateOf({HexCoord.origin: 2}, seed: 5),
        _left,
      );
      final second = rules.takeTurn(
        stateOf({HexCoord.origin: 2}, seed: 5),
        _left,
      );

      // Assert
      expect(numbersOn(first.state.board), numbersOn(second.state.board));
    });
  });

  group('MergeRules outcome', () {
    test('should_win_when_a_tile_equals_the_target', () {
      // Rule: MRG-08.
      // Arrange
      final rules = rulesWithTarget(8);
      final state = stateOf({
        const HexCoord(-1, 0): 4,
        const HexCoord(0, 0): 4,
      });

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert
      expect(rules.evaluate(result.state), Outcome.won);
    });

    test('should_keep_playing_when_the_target_has_not_appeared', () {
      // Rule: MRG-08.
      // Arrange
      final rules = rulesWithTarget(16);
      final state = stateOf({
        const HexCoord(-1, 0): 4,
        const HexCoord(0, 0): 4,
      });

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert
      expect(rules.evaluate(result.state), Outcome.playing);
    });

    test('should_lose_when_no_direction_changes_the_board', () {
      // Rule: MRG-09.
      // Arrange: radius 1, a ring alternating 4 and 2 around an 8
      final rules = rulesWithTarget();
      final state = stateOf(_blockedRadiusOne, radius: 1);

      // Act
      final outcome = rules.evaluate(state);

      // Assert
      expect(outcome, Outcome.lost);
    });

    test('should_keep_playing_when_a_full_board_still_has_a_merge', () {
      // Rule: MRG-09.
      // Arrange: the blocked board with one 2 turned into a 4
      final rules = rulesWithTarget();
      final state = stateOf({
        ..._blockedRadiusOne,
        const HexCoord(0, 1): 4,
      }, radius: 1);

      // Act
      final outcome = rules.evaluate(state);

      // Assert
      expect(outcome, Outcome.playing);
    });
  });

  group('MergeRules score', () {
    test('should_add_the_values_produced_when_several_lines_merge', () {
      // Rule: MRG-07.
      // Arrange: 2+2 on row 0 makes a 4; 4+4 on row 1 makes an 8
      final rules = rulesWithTarget();
      final state = stateOf({
        const HexCoord(-2, 0): 2,
        const HexCoord(-1, 0): 2,
        const HexCoord(-2, 1): 4,
        const HexCoord(-1, 1): 4,
      });

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert
      expect(result.points, 12);
    });

    test('should_score_zero_when_tiles_only_slide', () {
      // Rule: MRG-07.
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({const HexCoord(-1, 0): 2});

      // Act
      final result = rules.takeTurn(state, _right);

      // Assert
      expect(result.points, 0);
    });
  });

  group('MergeRules with tiles that have no value equality', () {
    test(
      'should_win_when_a_tile_without_value_equality_reaches_the_target',
      () {
        // Rule: MRG-08.
        // Arrange: 4 + 4 makes the target 8
        final rules = MergeRules<_FakeIdentityTile>(
          MergeScoring<_FakeIdentityTile>((tile) => tile.value),
          HexDirection.values,
          isTarget: (tile) => tile.value == 8,
        );
        final board =
            Board<_FakeIdentityTile>(TestShapes.hexagon(2), const HexGeometry())
              ..place(const HexCoord(-1, 0), _FakeIdentityTile(4))
              ..place(const HexCoord(0, 0), _FakeIdentityTile(4));
        final state = MergeState<_FakeIdentityTile>(
          board: board,
          pieces: WeightedPieceSource<_FakeIdentityTile>({
            _FakeIdentityTile(2): 1,
          }),
          random: SeededRandom(1),
        );

        // Act
        final result = rules.takeTurn(state, _right);

        // Assert
        expect(result.accepted, isTrue);
        expect(rules.evaluate(result.state), Outcome.won);
      },
    );

    test(
      'should_reject_the_slide_when_no_tile_without_value_equality_moves',
      () {
        // Rule: MRG-03.
        // Arrange: a lone tile already at the right edge
        final rules = MergeRules<_FakeIdentityTile>(
          MergeScoring<_FakeIdentityTile>((tile) => tile.value),
          HexDirection.values,
          isTarget: (tile) => tile.value == 8,
        );
        final board = Board<_FakeIdentityTile>(
          TestShapes.hexagon(2),
          const HexGeometry(),
        )..place(const HexCoord(2, 0), _FakeIdentityTile(2));
        final state = MergeState<_FakeIdentityTile>(
          board: board,
          pieces: WeightedPieceSource<_FakeIdentityTile>({
            _FakeIdentityTile(2): 1,
          }),
          random: SeededRandom(1),
        );

        // Act
        final result = rules.takeTurn(state, _right);

        // Assert
        expect(result.accepted, isFalse);
        expect(result.state.board.cellCount, 1);
      },
    );

    test(
      'should_accept_the_slide_when_tiles_without_value_equality_only_merge',
      () {
        // Rule: MRG-03.
        // Arrange: two 2s side by side at the right edge, so nothing slides
        final rules = MergeRules<_FakeIdentityTile>(
          MergeScoring<_FakeIdentityTile>((tile) => tile.value),
          HexDirection.values,
          isTarget: (tile) => tile.value == 8,
        );
        final board =
            Board<_FakeIdentityTile>(TestShapes.hexagon(2), const HexGeometry())
              ..place(const HexCoord(1, 0), _FakeIdentityTile(2))
              ..place(const HexCoord(2, 0), _FakeIdentityTile(2));
        final state = MergeState<_FakeIdentityTile>(
          board: board,
          pieces: WeightedPieceSource<_FakeIdentityTile>({
            _FakeIdentityTile(2): 1,
          }),
          random: SeededRandom(1),
        );

        // Act
        final result = rules.takeTurn(state, _right);

        // Assert
        expect(result.accepted, isTrue);
        expect(result.state.board.at(const HexCoord(2, 0)).value, 4);
      },
    );

    test(
      'should_accept_the_slide_when_a_tile_without_value_equality_only_moves',
      () {
        // Rule: MRG-03.
        // Arrange: a lone tile one step from the right edge
        final rules = MergeRules<_FakeIdentityTile>(
          MergeScoring<_FakeIdentityTile>((tile) => tile.value),
          HexDirection.values,
          isTarget: (tile) => tile.value == 8,
        );
        final board = Board<_FakeIdentityTile>(
          TestShapes.hexagon(2),
          const HexGeometry(),
        )..place(const HexCoord(1, 0), _FakeIdentityTile(2));
        final state = MergeState<_FakeIdentityTile>(
          board: board,
          pieces: WeightedPieceSource<_FakeIdentityTile>({
            _FakeIdentityTile(2): 1,
          }),
          random: SeededRandom(1),
        );

        // Act
        final result = rules.takeTurn(state, _right);

        // Assert
        expect(result.accepted, isTrue);
        expect(result.state.board.at(const HexCoord(2, 0)).value, 2);
      },
    );

    test('should_lose_when_no_slide_moves_a_tile_without_value_equality', () {
      // Rule: MRG-09.
      // Arrange: the blocked radius-1 board, built from identity tiles
      final rules = MergeRules<_FakeIdentityTile>(
        MergeScoring<_FakeIdentityTile>((tile) => tile.value),
        HexDirection.values,
        isTarget: (tile) => tile.value == 2048,
      );
      final board = Board<_FakeIdentityTile>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      );
      _blockedRadiusOne.forEach(
        (coord, value) => board.place(coord, _FakeIdentityTile(value)),
      );
      final state = MergeState<_FakeIdentityTile>(
        board: board,
        pieces: WeightedPieceSource<_FakeIdentityTile>({
          _FakeIdentityTile(2): 1,
        }),
        random: SeededRandom(1),
      );

      // Act
      final outcome = rules.evaluate(state);

      // Assert
      expect(outcome, Outcome.lost);
    });

    test('should_not_change_the_given_state_when_a_slide_is_validated', () {
      // Rule: MRG-03.
      // Arrange: two equal tiles a slide east would move and merge.
      final rules = rulesWithTarget();
      final state = stateOf({HexCoord.origin: 2, const HexCoord(-1, 0): 2});

      // Act
      final validation = rules.validate(state, _right);

      // Assert
      expect(validation.isAccepted, isTrue);
      expect(numbersOn(state.board), {
        HexCoord.origin: 2,
        const HexCoord(-1, 0): 2,
      });
      expect(state.score, 0);
    });

    test('should_not_change_the_given_state_when_the_match_is_evaluated', () {
      // Rule: MRG-09.
      // Arrange: tiles that every direction would move.
      final rules = rulesWithTarget();
      final state = stateOf({HexCoord.origin: 2, const HexCoord(-1, 0): 2});

      // Act
      final outcome = rules.evaluate(state);

      // Assert
      expect(outcome, Outcome.playing);
      expect(numbersOn(state.board), {
        HexCoord.origin: 2,
        const HexCoord(-1, 0): 2,
      });
      expect(state.score, 0);
    });

    test('should_leave_the_next_draw_unchanged_when_a_slide_is_validated', () {
      // Rule: MRG-03, MRG-11.
      // Arrange
      final rules = rulesWithTarget();
      final state = stateOf({const HexCoord(-1, 0): 2}, seed: 7);

      // Act
      rules.validate(state, _right);

      // Assert
      expect(state.random.nextInt(1000), SeededRandom(7).nextInt(1000));
    });
  });

  group('MergeRules on a square grid', () {
    /// Fresh rules for each test, so no test draws from another's
    /// generator.
    MergeRules<MergeTile> squareRules() => MergeRules.standard(
      MergeScoring<MergeTile>((tile) => tile.value),
      const FakeSquareGeometry().directions,
    );

    /// A [size] by [size] square board holding the given [tiles].
    MergeState<MergeTile> squareState(
      Map<FakeSquareCoord, int> tiles, {
      int size = 4,
    }) {
      final board = Board<MergeTile>(
        ShapeComposite([
          for (var y = 0; y < size; y++)
            for (var x = 0; x < size; x++) ShapeCell(FakeSquareCoord(x, y)),
        ]),
        const FakeSquareGeometry(),
      );
      tiles.forEach((coord, value) => board.place(coord, MergeTile(value)));
      return MergeState<MergeTile>(
        board: board,
        pieces: WeightedPieceSource<MergeTile>({MergeTile(2): 1}),
        random: SeededRandom(1),
      );
    }

    // Where a tile on (1, 1) of a 4 by 4 board ends when it slides.
    const edges = {
      FakeSquareDirection.east: FakeSquareCoord(3, 1),
      FakeSquareDirection.north: FakeSquareCoord(1, 3),
      FakeSquareDirection.west: FakeSquareCoord(0, 1),
      FakeSquareDirection.south: FakeSquareCoord(1, 0),
    };
    const start = FakeSquareCoord(1, 1);

    for (final direction in FakeSquareDirection.values) {
      test(
        'should_slide_a_tile_to_the_edge_when_sliding_${direction.name}',
        () {
          // Rule: MRG-03.
          // Arrange
          final state = squareState({start: 2});

          // Act
          final result = squareRules().takeTurn(state, SlideMove(direction));

          // Assert
          expect(result.accepted, isTrue);
          expect(result.state.board.at(edges[direction]!).value, 2);
          expect(result.state.board.isEmpty(start), isTrue);
          expect(result.state.board.cellCount, 2); // the slid tile + the spawn
          expect(
            result.events.whereType<TileSpawned<MergeTile>>(),
            hasLength(1),
          );
        },
      );

      test(
        'should_merge_at_the_edge_when_two_equal_tiles_slide_${direction.name}',
        () {
          // Rule: MRG-04.
          // Arrange
          final next = start + direction.step;
          final state = squareState({start: 2, next: 2});

          // Act
          final result = squareRules().takeTurn(state, SlideMove(direction));

          // Assert: both tiles meet at the edge as a single 4.
          final edge = edges[direction]!;
          expect(result.state.board.at(edge).value, 4);
          expect(result.points, 4);
          expect(result.state.score, 4);
          final merged = result.events
              .whereType<TilesMerged<MergeTile>>()
              .single;
          expect(merged.cells, {edge: MergeTile(4)});
        },
      );
    }

    test('should_merge_each_pair_once_when_four_equal_tiles_slide_east', () {
      // Rule: MRG-04.
      // Arrange
      final state = squareState({
        const FakeSquareCoord(0, 0): 2,
        const FakeSquareCoord(1, 0): 2,
        const FakeSquareCoord(2, 0): 2,
        const FakeSquareCoord(3, 0): 2,
      });

      // Act
      final result = squareRules().takeTurn(
        state,
        const SlideMove(FakeSquareDirection.east),
      );

      // Assert: 2 2 2 2 becomes _ _ 4 4, not _ _ _ 8.
      expect(result.state.board.at(const FakeSquareCoord(3, 0)).value, 4);
      expect(result.state.board.at(const FakeSquareCoord(2, 0)).value, 4);
      final merged = result.events.whereType<TilesMerged<MergeTile>>().single;
      expect(merged.cells, {
        const FakeSquareCoord(3, 0): MergeTile(4),
        const FakeSquareCoord(2, 0): MergeTile(4),
      });
      expect(result.points, 8);
    });

    test('should_not_merge_when_the_tiles_differ', () {
      // Rule: MRG-02.
      // Arrange
      final state = squareState({
        const FakeSquareCoord(0, 0): 2,
        const FakeSquareCoord(1, 0): 4,
      });

      // Act
      final result = squareRules().takeTurn(
        state,
        const SlideMove(FakeSquareDirection.east),
      );

      // Assert
      expect(result.state.board.at(const FakeSquareCoord(2, 0)).value, 2);
      expect(result.state.board.at(const FakeSquareCoord(3, 0)).value, 4);
      expect(result.events.whereType<TilesMerged<MergeTile>>(), isEmpty);
      expect(result.points, 0);
    });

    test('should_reject_the_slide_when_nothing_would_move', () {
      // Rule: MRG-03.
      // Arrange
      final state = squareState({const FakeSquareCoord(3, 0): 2});

      // Act
      final result = squareRules().takeTurn(
        state,
        const SlideMove(FakeSquareDirection.east),
      );

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'nothing moves');
      expect(result.state.board.cellCount, 1);
      expect(result.events, isEmpty);
      expect(result.points, 0);
    });

    test('should_win_when_two_tiles_merge_into_the_target', () {
      // Rule: MRG-08.
      // Arrange
      final state = squareState({
        const FakeSquareCoord(0, 0): 1024,
        const FakeSquareCoord(1, 0): 1024,
      });

      // Act
      final result = squareRules().takeTurn(
        state,
        const SlideMove(FakeSquareDirection.east),
      );

      // Assert
      expect(result.state.board.at(const FakeSquareCoord(3, 0)).value, 2048);
      expect(result.points, 2048);
      expect(result.outcome, Outcome.won);
    });

    test('should_lose_when_no_direction_changes_the_board', () {
      // Rule: MRG-09.
      // Arrange
      final state = squareState({
        const FakeSquareCoord(0, 0): 2,
        const FakeSquareCoord(1, 0): 4,
        const FakeSquareCoord(0, 1): 4,
        const FakeSquareCoord(1, 1): 2,
      }, size: 2);

      // Act
      final outcome = squareRules().evaluate(state);

      // Assert
      expect(outcome, Outcome.lost);
    });

    test('should_keep_playing_when_a_full_board_has_equal_neighbors', () {
      // Rule: MRG-09.
      // Arrange
      final state = squareState({
        const FakeSquareCoord(0, 0): 2,
        const FakeSquareCoord(1, 0): 2,
        const FakeSquareCoord(0, 1): 4,
        const FakeSquareCoord(1, 1): 8,
      }, size: 2);

      // Act
      final outcome = squareRules().evaluate(state);

      // Assert
      expect(outcome, Outcome.playing);
    });
  });
}

// A full radius-1 board where no neighbours are equal: the ring alternates
// 4 and 2 (an even cycle) and the centre is an 8.
final _blockedRadiusOne = {
  HexCoord(0, 0): 8,
  HexCoord(1, 0): 4,
  HexCoord(1, -1): 2,
  HexCoord(0, -1): 4,
  HexCoord(-1, 0): 2,
  HexCoord(-1, 1): 4,
  HexCoord(0, 1): 2,
};

/// A tile that overrides neither `==` nor `hashCode`, so two tiles are equal
/// only when they are the same object. The rules must still work with it.
final class _FakeIdentityTile implements IMergeable<_FakeIdentityTile> {
  _FakeIdentityTile(this.value);

  final int value;

  @override
  _FakeIdentityTile clone() => _FakeIdentityTile(value);

  @override
  bool canMergeWith(_FakeIdentityTile other) => value == other.value;

  @override
  _FakeIdentityTile mergeWith(_FakeIdentityTile other) =>
      _FakeIdentityTile(value + other.value);
}
