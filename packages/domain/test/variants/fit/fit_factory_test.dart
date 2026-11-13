import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/capabilities/i_move_counted.dart';
import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/engine/no_random.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/engine/level_id.dart';
import 'package:test/test.dart';

import '../../engine/fake_game.dart';
import '../../support/match_support.dart';
import 'fit_test_support.dart';

/// A started engine for [smallLevel], timed by [clock], as `main` would
/// assemble it from the factory.
GameEngine<PieceId, FitPlacement, FitState> _engine(
  FakeClock clock, {
  FakeRecordingListener? listener,
}) {
  final engine = startMatch(
    FitFactory(smallLevel(), const HexGeometry()),
    random: const NoRandom(),
    clock: clock,
  );
  if (listener != null) engine.subscribe(listener);
  return engine..start();
}

/// The factory's rules for [smallLevel], scored with the factory's policy
/// over [moves] and [time], and the state just before the winning placement.
(IGameRules<PieceId, FitPlacement, FitState>, FitState) _scoredBy(
  IMoveCounted moves,
  ITimed time,
) {
  final factory = FitFactory(smallLevel(), const HexGeometry());
  final rules = factory.createRules(
    factory.createScoringPolicy(moves, time),
    moves,
    time,
  );
  var state = factory.createInitialState(const NoRandom());
  for (final move in solution.sublist(0, 3)) {
    state = rules.takeTurn(state, move).state;
  }
  return (rules, state);
}

void _playAll(
  GameEngine<PieceId, FitPlacement, FitState> engine,
  List<FitPlacement> moves,
) {
  for (final move in moves) {
    engine.play(move);
  }
}

void main() {
  group('FitFactory', () {
    test('should_win_with_three_stars_when_solved_fast_in_minimum_moves', () {
      // Rule: FIT-07, FIT-12, FIT-14.
      // Arrange
      final listener = FakeRecordingListener();
      final engine = _engine(FakeClock(), listener: listener);

      // Act
      _playAll(engine, solution);

      // Assert
      expect(engine.phase, MatchPhase.victory);
      expect(engine.state.score, 3);
      final result = listener.events.whereType<MatchWon>().single.result;
      expect(result.score, 3);
      expect(result.won, isTrue);
      expect(result.stars, 3);
      expect(result.levelId, LevelId('test-1'));
    });

    test('should_report_the_playing_time_when_the_level_is_won', () {
      // Rule: FIT-14.
      // Arrange: 20 s pass before the moves, within the first time limit.
      final clock = FakeClock();
      final listener = FakeRecordingListener();
      final engine = _engine(clock, listener: listener);
      clock.time = const Duration(seconds: 20);

      // Act
      _playAll(engine, solution);

      // Assert
      final result = listener.events.whereType<MatchWon>().single.result;
      expect(result.elapsed, const Duration(seconds: 20));
      expect(result.stars, 3);
    });

    test('should_keep_the_move_count_when_moves_are_undone_and_redone', () {
      // Rule: FIT-09, FIT-10.
      // Arrange
      final engine = _engine(FakeClock());
      _playAll(engine, solution.sublist(0, 3));

      // Act: undo and redo everything, then win; still 4 moves.
      final undone = [for (var i = 0; i < 3; i++) engine.undo().accepted];
      final emptied = engine.state.board.cellCount;
      final redone = [for (var i = 0; i < 3; i++) engine.redo().accepted];
      _playAll(engine, [solution.last]);

      // Assert
      expect(undone, everyElement(isTrue));
      expect(emptied, 0);
      expect(redone, everyElement(isTrue));
      expect(engine.state.score, 3);
    });

    test('should_count_a_move_when_a_piece_is_placed_again_by_hand', () {
      // Rule: FIT-10, FIT-13.
      // Arrange
      final engine = _engine(FakeClock());
      _playAll(engine, [solution.first]);
      engine.undo();

      // Act: 5 placements by hand, one over the minimum of 4.
      _playAll(engine, solution);

      // Assert
      expect(engine.state.score, 2);
    });

    test(
      'should_lose_one_star_to_moves_and_one_to_time_when_both_pass_a_limit',
      () {
        // Rule: FIT-13.
        // Arrange
        final clock = FakeClock();
        final engine = _engine(clock);
        _playAll(engine, [solution.first]);
        engine.undo();
        clock.time = const Duration(seconds: 31);

        // Act: one star lost to moves (5 > 4), one to time (31 s > 30 s).
        _playAll(engine, solution);

        // Assert
        expect(engine.state.score, 1);
      },
    );

    test('should_keep_one_star_when_moves_and_time_take_two_each', () {
      // Rule: FIT-12, FIT-13.
      // Arrange
      final clock = FakeClock();
      final engine = _engine(clock);
      for (var i = 0; i < 3; i++) {
        _playAll(engine, [solution.first]);
        engine.undo();
      }
      clock.time = const Duration(seconds: 61);

      // Act: 7 moves (> 6) and 61 s (> 60 s).
      _playAll(engine, solution);

      // Assert
      expect(engine.state.score, 1);
    });

    test('should_not_count_paused_time_when_rating_the_level', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final engine = _engine(clock);
      _playAll(engine, solution.sublist(0, 3));
      engine.pause();
      clock.time = const Duration(minutes: 5);
      engine.resume();

      // Act
      _playAll(engine, [solution.last]);

      // Assert
      expect(engine.state.score, 3);
    });

    test('should_refuse_a_level_when_its_pieces_do_not_cover_the_figure', () {
      // Rule: FIT-02, FIT-07.
      // Arrange
      final factory = FitFactory(
        smallLevel(layout: '. . . . . . . .'),
        const HexGeometry(),
      );

      // Act
      FitState create() => factory.createInitialState(const NoRandom());

      // Assert
      expect(create, throwsArgumentError);
    });

    test('should_refuse_a_figure_when_it_has_anything_but_cells_and_holes', () {
      // Rule: FIT-01.
      // Arrange
      final factory = FitFactory(
        smallLevel(layout: '. x .'),
        const HexGeometry(),
      );

      // Act
      FitState create() => factory.createInitialState(const NoRandom());

      // Assert
      expect(create, throwsFormatException);
    });

    test('should_give_the_same_stars_when_the_moves_and_time_are_the_same', () {
      // Rule: FIT-12, FIT-13.
      // Arrange: one star lost to moves (4 committed plus the winning one:
      // 5 > 4), one to time (31 s > 30 s).
      final (rules, beforeWin) = _scoredBy(
        FakeMoveCounter(4),
        FakeTimed(const Duration(seconds: 31)),
      );

      // Act
      final once = rules.takeTurn(beforeWin, solution.last);
      final again = rules.takeTurn(beforeWin, solution.last);

      // Assert
      expect(once.points, 1);
      expect(again.points, once.points);
    });

    test('should_take_one_star_for_time_when_only_the_time_limit_passes', () {
      // Rule: FIT-11, FIT-13.
      // Arrange: minimum moves (3 committed plus the winning one), 31 s; time
      // must be counted once, not twice.
      final (rules, beforeWin) = _scoredBy(
        FakeMoveCounter(3),
        FakeTimed(const Duration(seconds: 31)),
      );

      // Act
      final result = rules.takeTurn(beforeWin, solution.last);

      // Assert
      expect(result.points, 2);
    });

    test('should_place_on_the_same_cells_when_the_anchor_is_the_same', () {
      // Rule: FIT-05.
      // Arrange
      final engine = _engine(FakeClock());

      // Act
      engine.play(FitPlacement(1, HexCoord(1, 0)));

      // Assert
      expect(engine.state.board.at(const HexCoord(2, 0)), const PieceId(1));
    });
  });
}
