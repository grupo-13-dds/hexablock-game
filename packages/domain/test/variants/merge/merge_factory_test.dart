import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/merge/merge_rules.dart';
import 'package:domain/variants/merge/merge_scoring.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import '../../engine/fake_game.dart';

import '../../geometry/fake_square_grid.dart';
import '../../support/match_support.dart';
import 'merge_test_support.dart';

// Whole games played through a session, built from MergeFactory (S17). The
// boards are filled so that the spawn after each move has exactly one empty
// cell to land on, which makes every expected board derivable by hand.

typedef _Engine =
    UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>;

const _right = SlideMove(HexDirection.east);
const _down = SlideMove(HexDirection.southEast); // toward +r

// Radius 1, only 2s spawn (so spawned numbers are known), tiles placed by hand.
_Engine _smallEngine(Map<HexCoord, int> tiles, {int target = 16}) {
  return sessionFor(
    const MergeFactory(HexGeometry()),
    (_, _) =>
        MergeRules(const MergeScoring(), HexDirection.values, target: target),
    stateOf(tiles, radius: 1, seed: 7),
  )..start();
}

/// A started session assembled from [factory]'s products, with [tiles]
/// placed on top of the factory's start state.
_Engine _engineWith(
  MergeFactory factory,
  Map<HexCoord, int> tiles, {
  int seed = 7,
}) {
  final start = initialStateOf(factory, seed);
  tiles.forEach((coord, value) => start.board.place(coord, MergeTile(value)));
  return sessionFor(
    factory,
    (moves, time) => factoryRules(factory, moves, time),
    start,
  )..start();
}

void main() {
  group('MergeFactory', () {
    test('should_identify_the_variant_when_asked_for_its_id', () {
      // Arrange
      const factory = MergeFactory(HexGeometry());

      // Act
      final id = factory.gameId;

      // Assert
      expect(id, const GameId('merge'));
    });

    test('should_start_with_the_configured_tiles_when_creating_the_state', () {
      // Rule: MRG-06.
      // Arrange
      const factory = MergeFactory(HexGeometry());

      // Act
      final state = initialStateOf(factory, 3);

      // Assert: radius 2 has 19 cells, two tiles of 2 or 4 to begin with
      expect(state.board.outline.size, 19);
      expect(state.board.cellCount, 2);
      expect(numbersOn(state.board).values, everyElement(isIn([2, 4])));
      expect(state.score, 0);
    });

    test('should_create_the_same_state_when_the_seed_is_the_same', () {
      // Rule: MRG-11.
      // Arrange
      const factory = MergeFactory(HexGeometry());

      // Act
      final first = initialStateOf(factory, 11);
      final second = initialStateOf(factory, 11);

      // Assert
      expect(numbersOn(first.board), numbersOn(second.board));
    });

    test('should_seed_the_match_generator_with_the_seed_when_it_starts', () {
      // Rule: MRG-11.
      // Arrange
      const factory = MergeFactory(HexGeometry());

      // Act
      final state = initialStateOf(factory, 11);

      // Assert: the match draws from a generator seeded with 11.
      expect(state.random.seed, 11);
    });

    test('should_recompute_the_slide_when_the_board_changed_after_validate', () {
      // Rule: MRG-03.
      // Arrange: validate on one board, then apply on a different board
      final rules = rulesWithTarget();
      final validated = stateOf({const HexCoord(-1, 0): 2});
      final other = stateOf({const HexCoord(-1, 0): 2, HexCoord.origin: 2});
      rules.validate(validated, _right);

      // Act
      rules.apply(other, _right, []);

      // Assert: the merge of the other board, not a slide from the earlier one
      expect(numbersOn(other.board), {const HexCoord(2, 0): 4});
    });

    test('should_score_the_same_points_when_a_move_is_undone_and_replayed', () {
      // Rule: MRG-07, MRG-10.
      // Arrange: a fixed clock, so only the move can decide the points. The two
      // 2s on row r=0 merge into a 4 when sliding right (+4).
      const factory = MergeFactory(HexGeometry());
      final session = sessionFor(
        factory,
        (moves, time) => factoryRules(factory, moves, time),
        stateOf({const HexCoord(-1, 0): 2, const HexCoord(0, 0): 2}, seed: 7),
      )..start();
      session.play(_right);
      final first = session.state.score;
      session.undo();

      // Act
      session.play(_right);

      // Assert: the policy keeps nothing between turns.
      expect([first, session.state.score], [4, 4]);
    });

    test('should_offer_undo_when_a_merge_match_is_assembled', () {
      // Rule: MRG-10, SOL-01.
      // Arrange / Act
      final session = startMatch(const MergeFactory(HexGeometry()), seed: 3);

      // Assert: its depth of one is pinned by the regular game's undo tests.
      expect(session, isA<IUndoable>());
    });
  });

  group('MergeFactory regular game', () {
    test('should_reach_the_expected_board_and_score_when_playing_a_game', () {
      // Rule: MRG-03, MRG-04, MRG-05, MRG-07, MRG-08.
      // Arrange: radius 1 (7 cells), target 16, full board. Rows by r, listing
      // q from left to right; every spawn is a 2 landing on the only empty cell.
      //   r=-1:  (0,-1)=8  (1,-1)=4
      //   r= 0:  (-1,0)=2  (0,0)=2  (1,0)=4
      //   r= 1:  (-1,1)=8  (0,1)=4
      final session = _smallEngine({
        const HexCoord(0, -1): 8,
        const HexCoord(1, -1): 4,
        const HexCoord(-1, 0): 2,
        const HexCoord(0, 0): 2,
        const HexCoord(1, 0): 4,
        const HexCoord(-1, 1): 8,
        const HexCoord(0, 1): 4,
      });
      final recorder = FakeRecordingListener<IMergeEvent>();
      session
        ..subscribeTurns(recorder)
        ..subscribeMatch(recorder.match);

      // Act 1: slide right. Row 0 from the leading edge is 4,2,2 -> [4,4], one
      // merge producing a 4 (+4). Other rows are already packed. The spawn 2
      // fills (-1,0), the only empty cell.
      session.play(_right);
      final afterFirst = session.state;

      // Act 2: slide right. Row 0 is 4,4,2 -> [8,2]: +8 (total 12). Spawn at (-1,0).
      session.play(_right);
      final afterSecond = session.state;

      // Act 3: slide right. Row 0 is 8,2,2 -> [8,4]: +4 (total 16). Spawn at (-1,0).
      session.play(_right);
      final afterThird = session.state;

      // Act 4: slide toward +r. Column q=0 from the leading edge is 4,4,8 ->
      // [8,8] (the merged 8 does not merge again): +8 (total 24). Other columns
      // are packed. The spawn 2 fills (0,-1).
      session.play(_down);
      final afterFourth = session.state;

      // Act 5: slide right. Row 0 is 8,8,2 -> [16,2] (+16); row 1 is 8,8 ->
      // [16] (+16); total 24 + 32 = 56. 16 is the target: announced, and the
      // game goes on.
      session.play(_right);
      final afterFifth = session.state;

      // Assert
      expect(afterFirst.score, 4);
      expect(numbersOn(afterFirst.board), {
        const HexCoord(0, -1): 8,
        const HexCoord(1, -1): 4,
        const HexCoord(-1, 0): 2,
        const HexCoord(0, 0): 4,
        const HexCoord(1, 0): 4,
        const HexCoord(-1, 1): 8,
        const HexCoord(0, 1): 4,
      });
      expect(afterSecond.score, 12);
      expect(afterThird.score, 16);
      expect(numbersOn(afterThird.board), {
        const HexCoord(0, -1): 8,
        const HexCoord(1, -1): 4,
        const HexCoord(-1, 0): 2,
        const HexCoord(0, 0): 4,
        const HexCoord(1, 0): 8,
        const HexCoord(-1, 1): 8,
        const HexCoord(0, 1): 4,
      });
      expect(afterFourth.score, 24);
      expect(numbersOn(afterFourth.board), {
        const HexCoord(0, -1): 2,
        const HexCoord(1, -1): 4,
        const HexCoord(-1, 0): 2,
        const HexCoord(0, 0): 8,
        const HexCoord(1, 0): 8,
        const HexCoord(-1, 1): 8,
        const HexCoord(0, 1): 8,
      });
      expect(afterFifth.score, 56);
      expect(afterFifth.board.at(const HexCoord(1, 0)), MergeTile(16));
      expect(afterFifth.board.at(const HexCoord(0, 1)), MergeTile(16));
      expect(afterFifth.board.at(const HexCoord(0, 0)), MergeTile(2));
      // The fifth slide makes two 16s, the target: the match is won.
      expect(session.phase, MatchPhase.victory);
    });

    test('should_play_the_same_game_when_the_seed_is_the_same', () {
      // Rule: MRG-11.
      // Arrange: radius 2, standard spawns, so the spawns are really random
      const factory = MergeFactory(HexGeometry());
      final first = _engineWith(factory, {}, seed: 21);
      final second = _engineWith(factory, {}, seed: 21);

      // Act
      for (final session in [first, second]) {
        for (final move in const [_right, _down, _right]) {
          session.play(move);
        }
      }

      // Assert
      expect(numbersOn(first.state.board), numbersOn(second.state.board));
      expect(first.state.score, second.state.score);
    });
  });

  group('MergeFactory edge cases', () {
    test('should_leave_the_state_unchanged_when_the_move_is_rejected', () {
      // Rule: MRG-03.
      // Arrange
      final session = _smallEngine({const HexCoord(1, 0): 2});
      final recorder = FakeRecordingListener<IMergeEvent>();
      session
        ..subscribeTurns(recorder)
        ..subscribeMatch(recorder.match);

      // Act
      final played = session.play(_right).accepted;

      // Assert
      expect(played, isFalse);
      expect(numbersOn(session.state.board), {const HexCoord(1, 0): 2});
      expect(session.state.score, 0);
      expect(recorder.events.whereType<MoveRejected>(), hasLength(1));
      expect(session.phase, MatchPhase.playing);
    });

    test('should_restore_the_exact_board_and_score_when_undoing_one_move', () {
      // Rule: MRG-10.
      // Arrange: radius 2 so the spawn is random
      final session = _engineWith(const MergeFactory(HexGeometry()), {
        HexCoord.origin: 2,
        const HexCoord(-1, 0): 2,
      }, seed: 5);
      final before = numbersOn(session.state.board);
      session.play(_right);

      // Act
      final undone = session.undo().accepted;

      // Assert
      expect(undone, isTrue);
      expect(numbersOn(session.state.board), before);
      expect(session.state.score, 0);
    });

    test('should_fail_the_second_undo_when_the_history_holds_one_move', () {
      // Rule: MRG-10.
      // Arrange
      final session = _engineWith(const MergeFactory(HexGeometry()), {
        HexCoord.origin: 2,
      }, seed: 5);
      final first = session.play(_right).accepted;
      final second = session.play(SlideMove(HexDirection.west)).accepted;
      final undone = session.undo().accepted;

      // Act
      final undoneAgain = session.undo().accepted;

      // Assert
      expect(first, isTrue);
      expect(second, isTrue);
      expect(undone, isTrue);
      expect(undoneAgain, isFalse);
    });

    test('should_replay_the_same_spawn_when_redoing_a_move', () {
      // Rule: MRG-10.
      // Arrange
      final session = _engineWith(const MergeFactory(HexGeometry()), {
        HexCoord.origin: 2,
      }, seed: 9);
      session.play(_right);
      final played = numbersOn(session.state.board);
      session.undo();

      // Act
      final redone = session.redo().accepted;

      // Assert
      expect(redone, isTrue);
      expect(numbersOn(session.state.board), played);
    });

    test('should_spawn_the_same_tile_when_an_undone_slide_is_played_again', () {
      // Rule: MRG-10.
      // Arrange: radius 2, so the spawn really is random.
      final session = _engineWith(const MergeFactory(HexGeometry()), {
        HexCoord.origin: 2,
      }, seed: 9);
      session.play(_right);
      final first = numbersOn(session.state.board);
      session.undo();

      // Act
      session.play(_right);

      // Assert
      expect(numbersOn(session.state.board), first);
    });

    test('should_draw_the_same_next_spawn_when_an_undo_is_redone', () {
      // Rule: MRG-10, MRG-11.
      // Arrange: two matches with the same seed; the second undoes and
      // redoes its first slide before both slide back.
      const left = SlideMove(HexDirection.west);
      final straight = _engineWith(const MergeFactory(HexGeometry()), {
        HexCoord.origin: 2,
      }, seed: 9)..play(_right);
      final redone =
          _engineWith(const MergeFactory(HexGeometry()), {
              HexCoord.origin: 2,
            }, seed: 9)
            ..play(_right)
            ..undo()
            ..redo();

      // Act
      final results = [straight.play(left), redone.play(left)];

      // Assert: the spawn after the redo is the one a straight game draws.
      expect([for (final r in results) r.accepted], [true, true]);
      expect(numbersOn(redone.state.board), numbersOn(straight.state.board));
    });

    test('should_win_when_the_target_tile_first_appears', () {
      // Rule: MRG-08.
      // Arrange: target 8; 4 + 4 -> 8
      final session = _smallEngine(target: 8, {
        const HexCoord(-1, 0): 4,
        const HexCoord(0, 0): 4,
      });
      final recorder = FakeRecordingListener<IMergeEvent>();
      session.subscribeMatch(recorder.match);

      // Act
      session.play(_right);

      // Assert
      expect(session.phase, MatchPhase.victory);
      expect(recorder.events.whereType<MatchWon>(), hasLength(1));
    });

    test('should_go_on_with_the_same_board_when_the_player_keeps_playing', () {
      // Rule: MRG-08.
      // Arrange: target 8, won with 4 + 4 -> 8.
      final session = _smallEngine(target: 8, {
        const HexCoord(-1, 0): 4,
        const HexCoord(0, 0): 4,
      })..play(_right);
      final won = numbersOn(session.state.board);

      // Act
      final result = session.resume();

      // Assert
      expect(result.accepted, isTrue);
      expect(session.phase, MatchPhase.playing);
      expect(numbersOn(session.state.board), won);
    });

    test('should_refuse_undo_when_the_match_is_won', () {
      // Rule: MRG-10.
      // Arrange: target 8, won with 4 + 4 -> 8.
      final session = _smallEngine(target: 8, {
        const HexCoord(-1, 0): 4,
        const HexCoord(0, 0): 4,
      })..play(_right);

      // Act
      final result = session.undo();

      // Assert
      expect(result.accepted, isFalse);
      expect(session.phase, MatchPhase.victory);
    });

    test('should_take_the_victory_back_when_the_winning_move_is_undone', () {
      // Rule: MRG-08, MRG-10.
      // Arrange: target 8, won with 4 + 4 -> 8, then kept playing.
      final session =
          _smallEngine(target: 8, {
              const HexCoord(-1, 0): 4,
              const HexCoord(0, 0): 4,
            })
            ..play(_right)
            ..resume();

      // Act
      session.undo();

      // Assert
      expect(session.phase, MatchPhase.playing);
      expect(session.state.targetReached, isFalse);
    });

    test('should_end_in_game_over_when_no_move_changes_the_board', () {
      // Rule: MRG-09.
      // Arrange: a ring of 4,2,4,2,4,2 around an empty centre, plus an 8 that
      // will be moved into the centre. Sliding right moves the 8 from (-1,0)
      // to (0,0) and (1,0) stays; the spawn 2 fills (-1,0). The final board
      // has the ring 4,2,4,2,4,2 around an 8: no equal neighbours, so blocked.
      final session = _smallEngine({
        const HexCoord(1, 0): 4,
        const HexCoord(1, -1): 2,
        const HexCoord(0, -1): 4,
        const HexCoord(-1, 0): 8,
        const HexCoord(-1, 1): 4,
        const HexCoord(0, 1): 2,
      });
      final recorder = FakeRecordingListener<IMergeEvent>();
      session
        ..subscribeTurns(recorder)
        ..subscribeMatch(recorder.match);

      // Act
      session.play(_right);

      // Assert
      expect(session.state.board.cellCount, 7);
      expect(session.state.board.at(const HexCoord(-1, 0)), MergeTile(2));
      expect(session.state.board.at(HexCoord.origin), MergeTile(8));
      expect(session.phase, MatchPhase.gameOver);
      expect(recorder.events, anyElement(isA<MatchLost>()));
    });

    test('should_refuse_undo_when_the_game_is_lost', () {
      // Rule: MRG-10.
      // Arrange: the blocked board of the game-over test, reached by a slide.
      final session = _smallEngine({
        const HexCoord(1, 0): 4,
        const HexCoord(1, -1): 2,
        const HexCoord(0, -1): 4,
        const HexCoord(-1, 0): 8,
        const HexCoord(-1, 1): 4,
        const HexCoord(0, 1): 2,
      });
      session.play(_right);
      final lost = numbersOn(session.state.board);

      // Act
      final result = session.undo();

      // Assert
      expect(result.accepted, isFalse);
      // The history still has the slide; game over is what refuses it.
      expect(session.canUndo, isTrue);
      expect(session.phase, MatchPhase.gameOver);
      expect(numbersOn(session.state.board), lost);
    });
  });

  group('MergeFactory on a square grid', () {
    test('should_play_a_whole_match_when_the_grid_is_square', () {
      // Rule: MRG-03, MRG-06.
      // Arrange: the same factory, given the square grid instead of the
      // hexagonal one; nothing else changes.
      final session = startMatch(
        const MergeFactory(FakeSquareGeometry()),
        seed: 3,
      )..start();
      final start = session.copyState();

      // Act: slide around until the match ends or 200 slides were tried.
      var accepted = 0;
      for (var i = 0; i < 200 && session.phase == MatchPhase.playing; i++) {
        final direction = FakeSquareDirection.values[i % 4];
        if (session.play(SlideMove(direction)).accepted) accepted++;
      }

      // Assert: a 5 by 5 board (radius 2), two starting tiles, and moves
      // that spawn on it.
      expect(start.board.outline.size, 25);
      expect(start.board.cellCount, 2);
      expect(accepted, greaterThan(0));
      expect(session.moves, accepted);
    });
  });
}
