import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/commands/i_command.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/points_scored.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/states/match_actions.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:domain/shared/weighted_piece_source.dart';
import 'package:domain/variants/merge/merge_rules.dart';
import 'package:domain/variants/merge/merge_scoring.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import '../../engine/fake_game.dart';
import 'merge_test_support.dart';

/// A command that does nothing, to fill a history.
final class _FakeCommand implements ICommand<Object> {
  @override
  Object execute() => this;

  @override
  void undo() {}

  @override
  void redo() {}
}

// Whole games played through GameEngine, built from MergeFactory (S17). The
// boards are filled so that the spawn after each move has exactly one empty
// cell to land on, which makes every expected board derivable by hand.

typedef _Engine = GameEngine<MergeTile, SlideMove, MergeState<MergeTile>>;

final class _FakeRecorder implements IDomainEventListener {
  final List<IDomainEvent> events = [];

  @override
  void onEvent(IDomainEvent event) => events.add(event);
}

const _right = SlideMove(HexDirection.east);
const _down = SlideMove(HexDirection.southEast); // toward +r

// Radius 1, only 2s spawn (so spawned numbers are known), tiles placed by hand.
_Engine _smallEngine(Map<HexCoord, int> tiles, {int target = 16}) {
  final random = SeededRandom(7);
  return _Engine(
    MergeRules.standard(
      WeightedPieceSource<MergeTile>([(MergeTile(2), 1)]),
      MergeScoring<MergeTile>((tile) => tile.value),
      random,
      HexDirection.values,
      target: target,
    ),
    stateOf(tiles, radius: 1),
    random: random,
    moveCounter: MoveCounter(),
    timer: MatchTimer(FakeClock()),
    history: const MergeFactory().createHistory(),
    listenerErrors: FakeListenerErrorSink.expectingNone(),
    initial: const MenuState(),
  )..dispatch(const StartMatch());
}

/// A started engine assembled from [factory] in the composition root's
/// order, with [tiles] placed on top of the factory's start state.
_Engine _engineWith(
  MergeFactory factory,
  Map<HexCoord, int> tiles, {
  int seed = 7,
}) {
  final counter = MoveCounter();
  final timer = MatchTimer(FakeClock());
  final random = SeededRandom(seed);
  final scoring = factory.createScoringPolicy(counter, timer);
  final rules = factory.createRules(scoring, counter, timer, random);
  final start = factory.createInitialState(random);
  tiles.forEach((coord, value) => start.board.place(coord, MergeTile(value)));
  return _Engine(
    rules,
    start,
    random: random,
    moveCounter: counter,
    timer: timer,
    history: factory.createHistory(),
    listenerErrors: FakeListenerErrorSink.expectingNone(),
    initial: const MenuState(),
  )..dispatch(const StartMatch());
}

void main() {
  group('MergeFactory', () {
    test('should_identify_the_variant_when_asked_for_its_id', () {
      // Arrange
      const factory = MergeFactory();

      // Act
      final id = factory.gameId;

      // Assert
      expect(id, const GameId('merge'));
    });

    test('should_start_with_the_configured_tiles_when_creating_the_state', () {
      // Rule: MRG-06.
      // Arrange
      const factory = MergeFactory();

      // Act
      final state = factory.createInitialState(SeededRandom(3));

      // Assert: radius 2 has 19 cells, two tiles of 2 or 4 to begin with
      expect(state.board.outline.size, 19);
      expect(state.board.cellCount, 2);
      expect(numbersOn(state.board).values, everyElement(isIn([2, 4])));
      expect(state.score, 0);
    });

    test('should_create_the_same_state_when_the_seed_is_the_same', () {
      // Rule: MRG-11.
      // Arrange
      const factory = MergeFactory();

      // Act
      final first = factory.createInitialState(SeededRandom(11));
      final second = factory.createInitialState(SeededRandom(11));

      // Assert
      expect(numbersOn(first.board), numbersOn(second.board));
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
      const factory = MergeFactory();
      final counter = MoveCounter();
      final timer = MatchTimer(FakeClock());
      final random = SeededRandom(7);
      final scoring = factory.createScoringPolicy(counter, timer);
      final engine = _Engine(
        factory.createRules(scoring, counter, timer, random),
        stateOf({const HexCoord(-1, 0): 2, const HexCoord(0, 0): 2}),
        random: random,
        moveCounter: counter,
        timer: timer,
        history: factory.createHistory(),
        listenerErrors: FakeListenerErrorSink.expectingNone(),
        initial: const MenuState(),
      )..dispatch(const StartMatch());
      final recorder = _FakeRecorder();
      engine
        ..subscribe(recorder)
        ..dispatch(PlayMove(_right))
        ..dispatch(const UndoMove());

      // Act
      engine.dispatch(PlayMove(_right));

      // Assert: the policy keeps nothing between turns.
      final points = recorder.events.whereType<PointsScored>().map(
        (event) => event.points,
      );
      expect(points, [4, 4]);
      expect(engine.state.score, 4);
    });

    test('should_allow_one_undo_only_when_creating_the_history', () {
      // Rule: MRG-10.
      // Arrange
      const factory = MergeFactory();

      final history = factory.createHistory()
        ..record(_FakeCommand())
        ..record(_FakeCommand());

      // Act
      final undone = [history.undo(), history.undo()];

      // Assert
      expect(undone, [true, false]);
    });
  });

  group('MergeFactory regular game', () {
    test('should_reach_the_expected_board_and_score_when_playing_a_game', () {
      // Rule: MRG-03, MRG-04, MRG-05, MRG-07.
      // Arrange: radius 1 (7 cells), target 16, full board. Rows by r, listing
      // q from left to right; every spawn is a 2 landing on the only empty cell.
      //   r=-1:  (0,-1)=8  (1,-1)=4
      //   r= 0:  (-1,0)=2  (0,0)=2  (1,0)=4
      //   r= 1:  (-1,1)=8  (0,1)=4
      final engine = _smallEngine({
        const HexCoord(0, -1): 8,
        const HexCoord(1, -1): 4,
        const HexCoord(-1, 0): 2,
        const HexCoord(0, 0): 2,
        const HexCoord(1, 0): 4,
        const HexCoord(-1, 1): 8,
        const HexCoord(0, 1): 4,
      });
      final recorder = _FakeRecorder();
      engine.subscribe(recorder);

      // Act 1: slide right. Row 0 from the leading edge is 4,2,2 -> [4,4], one
      // merge producing a 4 (+4). Other rows are already packed. The spawn 2
      // fills (-1,0), the only empty cell.
      engine.dispatch(PlayMove(_right));
      final afterFirst = engine.state;

      // Act 2: slide right. Row 0 is 4,4,2 -> [8,2]: +8 (total 12). Spawn at (-1,0).
      engine.dispatch(PlayMove(_right));
      final afterSecond = engine.state;

      // Act 3: slide right. Row 0 is 8,2,2 -> [8,4]: +4 (total 16). Spawn at (-1,0).
      engine.dispatch(PlayMove(_right));
      final afterThird = engine.state;

      // Act 4: slide toward +r. Column q=0 from the leading edge is 4,4,8 ->
      // [8,8] (the merged 8 does not merge again): +8 (total 24). Other columns
      // are packed. The spawn 2 fills (0,-1).
      engine.dispatch(PlayMove(_down));
      final afterFourth = engine.state;

      // Act 5: slide right. Row 0 is 8,8,2 -> [16,2] (+16); row 1 is 8,8 ->
      // [16] (+16); total 24 + 32 = 56. 16 is the target: victory.
      engine.dispatch(PlayMove(_right));
      final afterFifth = engine.state;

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
      expect(engine.phase, MatchPhase.victory);
      expect(recorder.events.last, isA<MatchWon>());
    });

    test('should_play_the_same_game_when_the_seed_is_the_same', () {
      // Rule: MRG-11.
      // Arrange: radius 2, standard spawns, so the spawns are really random
      const factory = MergeFactory();
      final first = _engineWith(factory, {}, seed: 21);
      final second = _engineWith(factory, {}, seed: 21);

      // Act
      for (final engine in [first, second]) {
        for (final move in const [_right, _down, _right]) {
          engine.dispatch(PlayMove(move));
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
      final engine = _smallEngine({const HexCoord(1, 0): 2});
      final recorder = _FakeRecorder();
      engine.subscribe(recorder);

      // Act
      final played = engine.dispatch(PlayMove(_right)).accepted;

      // Assert
      expect(played, isFalse);
      expect(numbersOn(engine.state.board), {const HexCoord(1, 0): 2});
      expect(engine.state.score, 0);
      expect(recorder.events.whereType<MoveRejected>(), hasLength(1));
      expect(engine.phase, MatchPhase.playing);
    });

    test('should_restore_the_exact_board_and_score_when_undoing_one_move', () {
      // Rule: MRG-10.
      // Arrange: radius 2 so the spawn is random
      final engine = _engineWith(const MergeFactory(), {
        HexCoord.origin: 2,
        const HexCoord(-1, 0): 2,
      }, seed: 5);
      final before = numbersOn(engine.state.board);
      engine.dispatch(PlayMove(_right));

      // Act
      final undone = engine.dispatch(const UndoMove()).accepted;

      // Assert
      expect(undone, isTrue);
      expect(numbersOn(engine.state.board), before);
      expect(engine.state.score, 0);
    });

    test('should_fail_the_second_undo_when_the_history_holds_one_move', () {
      // Rule: MRG-10.
      // Arrange
      final engine = _engineWith(const MergeFactory(), {
        HexCoord.origin: 2,
      }, seed: 5);
      final first = engine.dispatch(PlayMove(_right)).accepted;
      final second = engine
          .dispatch(PlayMove(SlideMove(HexDirection.west)))
          .accepted;
      final undone = engine.dispatch(const UndoMove()).accepted;

      // Act
      final undoneAgain = engine.dispatch(const UndoMove()).accepted;

      // Assert
      expect(first, isTrue);
      expect(second, isTrue);
      expect(undone, isTrue);
      expect(undoneAgain, isFalse);
    });

    test('should_replay_the_same_spawn_when_redoing_a_move', () {
      // Rule: MRG-10.
      // Arrange
      final engine = _engineWith(const MergeFactory(), {
        HexCoord.origin: 2,
      }, seed: 9);
      engine.dispatch(PlayMove(_right));
      final played = numbersOn(engine.state.board);
      engine.dispatch(const UndoMove());

      // Act
      final redone = engine.dispatch(const RedoMove()).accepted;

      // Assert
      expect(redone, isTrue);
      expect(numbersOn(engine.state.board), played);
    });

    test('should_spawn_the_same_tile_when_an_undone_slide_is_played_again', () {
      // Rule: MRG-10.
      // Arrange: radius 2, so the spawn really is random.
      final engine = _engineWith(const MergeFactory(), {
        HexCoord.origin: 2,
      }, seed: 9);
      engine.dispatch(PlayMove(_right));
      final first = numbersOn(engine.state.board);
      engine.dispatch(const UndoMove());

      // Act
      engine.dispatch(PlayMove(_right));

      // Assert
      expect(numbersOn(engine.state.board), first);
    });

    test('should_draw_the_same_next_spawn_when_an_undo_is_redone', () {
      // Rule: MRG-10, MRG-11.
      // Arrange: two matches with the same seed; the second undoes and
      // redoes its first slide before both slide back.
      const left = SlideMove(HexDirection.west);
      final straight = _engineWith(const MergeFactory(), {
        HexCoord.origin: 2,
      }, seed: 9)..dispatch(const PlayMove(_right));
      final redone =
          _engineWith(const MergeFactory(), {HexCoord.origin: 2}, seed: 9)
            ..dispatch(const PlayMove(_right))
            ..dispatch(const UndoMove())
            ..dispatch(const RedoMove());

      // Act
      final results = [
        straight.dispatch(const PlayMove(left)),
        redone.dispatch(const PlayMove(left)),
      ];

      // Assert: the spawn after the redo is the one a straight game draws.
      expect([for (final r in results) r.accepted], [true, true]);
      expect(numbersOn(redone.state.board), numbersOn(straight.state.board));
    });

    test('should_end_in_victory_when_the_target_tile_appears', () {
      // Rule: MRG-08.
      // Arrange: target 8; 4 + 4 -> 8
      final engine = _smallEngine(target: 8, {
        const HexCoord(-1, 0): 4,
        const HexCoord(0, 0): 4,
      });
      final recorder = _FakeRecorder();
      engine.subscribe(recorder);

      // Act
      engine.dispatch(PlayMove(_right));

      // Assert: the 8 sits at the edge (1,0) and scores 8
      expect(engine.state.board.at(const HexCoord(1, 0)), MergeTile(8));
      expect(engine.state.score, 8);
      expect(engine.phase, MatchPhase.victory);
      expect(recorder.events.whereType<MatchWon>().single.score, 8);
    });

    test('should_end_in_game_over_when_no_move_changes_the_board', () {
      // Rule: MRG-09.
      // Arrange: a ring of 4,2,4,2,4,2 around an empty centre, plus an 8 that
      // will be moved into the centre. Sliding right moves the 8 from (-1,0)
      // to (0,0) and (1,0) stays; the spawn 2 fills (-1,0). The final board
      // has the ring 4,2,4,2,4,2 around an 8: no equal neighbours, so blocked.
      final engine = _smallEngine({
        const HexCoord(1, 0): 4,
        const HexCoord(1, -1): 2,
        const HexCoord(0, -1): 4,
        const HexCoord(-1, 0): 8,
        const HexCoord(-1, 1): 4,
        const HexCoord(0, 1): 2,
      });
      final recorder = _FakeRecorder();
      engine.subscribe(recorder);

      // Act
      engine.dispatch(PlayMove(_right));

      // Assert
      expect(engine.state.board.cellCount, 7);
      expect(engine.state.board.at(const HexCoord(-1, 0)), MergeTile(2));
      expect(engine.state.board.at(HexCoord.origin), MergeTile(8));
      expect(engine.phase, MatchPhase.gameOver);
      expect(recorder.events.last, isA<MatchLost>());
    });

    test('should_refuse_undo_when_the_game_is_lost', () {
      // Rule: MRG-10.
      // Arrange: the blocked board of the game-over test, reached by a slide.
      final engine = _smallEngine({
        const HexCoord(1, 0): 4,
        const HexCoord(1, -1): 2,
        const HexCoord(0, -1): 4,
        const HexCoord(-1, 0): 8,
        const HexCoord(-1, 1): 4,
        const HexCoord(0, 1): 2,
      });
      engine.dispatch(PlayMove(_right));
      final lost = numbersOn(engine.state.board);

      // Act
      final result = engine.dispatch(const UndoMove());

      // Assert
      expect(result.accepted, isFalse);
      // The history still has the slide; game over is what refuses it.
      expect(engine.canUndo, isTrue);
      expect(engine.phase, MatchPhase.gameOver);
      expect(numbersOn(engine.state.board), lost);
    });
  });
}
