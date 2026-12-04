import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/capabilities/i_move_counted.dart';
import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/engine/undoable_game_session.dart';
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

/// A started session for [smallLevel], timed by [clock], as the start-game
/// use case will assemble it from the factory.
UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent> _engine(
  FakeClock clock, {
  FakeRecordingListener<IFitEvent>? listener,
}) {
  final session = startMatch(
    FitFactory(smallLevel(), const HexGeometry()),
    seed: 1,
    clock: clock,
  );
  if (listener != null) {
    session
      ..subscribeTurns(listener)
      ..subscribeMatch(listener.match);
  }
  return session..start();
}

/// The factory's rules for [smallLevel], scored with the factory's policy
/// over [moves] and [time], and the state just before the winning placement.
(IGameRules<PieceId, FitPlacement, FitState, IFitEvent>, FitState) _scoredBy(
  IMoveCounted moves,
  ITimed time,
) {
  final factory = FitFactory(smallLevel(), const HexGeometry());
  final rules = factory.createRules(
    factory.createScoringPolicy(moves, time),
    moves,
    time,
  );
  var state = initialStateOf(factory, 1);
  for (final move in solution.sublist(0, 3)) {
    state = rules.takeTurn(state, move).state;
  }
  return (rules, state);
}

void _playAll(
  UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent> session,
  List<FitPlacement> moves,
) {
  for (final move in moves) {
    session.play(move);
  }
}

void main() {
  group('FitFactory', () {
    test('should_offer_undo_when_a_fit_match_is_assembled', () {
      // Rule: FIT-09, SOL-01.
      // Arrange / Act
      final session = startMatch(
        FitFactory(smallLevel(), const HexGeometry()),
        seed: 1,
      );

      // Assert
      expect(session, isA<IUndoable>());
    });

    test('should_win_with_three_stars_when_solved_fast_in_minimum_moves', () {
      // Rule: FIT-07, FIT-12, FIT-14.
      // Arrange
      final listener = FakeRecordingListener<IFitEvent>();
      final session = _engine(FakeClock(), listener: listener);

      // Act
      _playAll(session, solution);

      // Assert
      expect(session.phase, MatchPhase.victory);
      expect(session.state.score, 3);
      final result = listener.events.whereType<MatchWon>().single.result;
      expect(result.score, 3);
      expect(result.won, isTrue);
      expect(result.levelId, LevelId('test-1'));
    });

    test('should_report_the_playing_time_when_the_level_is_won', () {
      // Rule: FIT-14.
      // Arrange: 20 s pass before the moves, within the first time limit.
      final clock = FakeClock();
      final listener = FakeRecordingListener<IFitEvent>();
      final session = _engine(clock, listener: listener);
      clock.time = const Duration(seconds: 20);

      // Act
      _playAll(session, solution);

      // Assert
      final result = listener.events.whereType<MatchWon>().single.result;
      expect(result.elapsed, const Duration(seconds: 20));
      expect(result.score, 3);
    });

    test('should_keep_the_move_count_when_moves_are_undone_and_redone', () {
      // Rule: FIT-09, FIT-10.
      // Arrange
      final session = _engine(FakeClock());
      _playAll(session, solution.sublist(0, 3));

      // Act: undo and redo everything, then win; still 4 moves.
      final undone = [for (var i = 0; i < 3; i++) session.undo().accepted];
      final emptied = session.state.board.cellCount;
      final redone = [for (var i = 0; i < 3; i++) session.redo().accepted];
      _playAll(session, [solution.last]);

      // Assert
      expect(undone, everyElement(isTrue));
      expect(emptied, 0);
      expect(redone, everyElement(isTrue));
      expect(session.state.score, 3);
    });

    test('should_count_a_move_when_a_piece_is_placed_again_by_hand', () {
      // Rule: FIT-10, FIT-13.
      // Arrange
      final session = _engine(FakeClock());
      _playAll(session, [solution.first]);
      session.undo();

      // Act: 5 placements by hand, one over the minimum of 4.
      _playAll(session, solution);

      // Assert
      expect(session.state.score, 2);
    });

    test(
      'should_lose_one_star_to_moves_and_one_to_time_when_both_pass_a_limit',
      () {
        // Rule: FIT-13.
        // Arrange
        final clock = FakeClock();
        final session = _engine(clock);
        _playAll(session, [solution.first]);
        session.undo();
        clock.time = const Duration(seconds: 31);

        // Act: one star lost to moves (5 > 4), one to time (31 s > 30 s).
        _playAll(session, solution);

        // Assert
        expect(session.state.score, 1);
      },
    );

    test('should_keep_one_star_when_moves_and_time_take_two_each', () {
      // Rule: FIT-12, FIT-13.
      // Arrange
      final clock = FakeClock();
      final session = _engine(clock);
      for (var i = 0; i < 3; i++) {
        _playAll(session, [solution.first]);
        session.undo();
      }
      clock.time = const Duration(seconds: 61);

      // Act: 7 moves (> 6) and 61 s (> 60 s).
      _playAll(session, solution);

      // Assert
      expect(session.state.score, 1);
    });

    test('should_not_count_paused_time_when_rating_the_level', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final session = _engine(clock);
      _playAll(session, solution.sublist(0, 3));
      session.pause();
      clock.time = const Duration(minutes: 5);
      session.resume();

      // Act
      _playAll(session, [solution.last]);

      // Assert
      expect(session.state.score, 3);
    });

    test('should_refuse_a_level_when_its_pieces_do_not_cover_the_figure', () {
      // Rule: FIT-02, FIT-07.
      // Arrange
      final factory = FitFactory(
        smallLevel(figure: '. . . . . . . .'),
        const HexGeometry(),
      );

      // Act
      FitState create() => initialStateOf(factory, 1);

      // Assert
      expect(create, throwsArgumentError);
    });

    test(
      'should_name_every_match_with_the_same_id_when_any_level_is_given',
      () {
        // Arrange
        final factory = FitFactory(smallLevel(), const HexGeometry());

        // Act
        final id = factory.gameId;

        // Assert: the id needs no level, so main can name the game before
        // reading any.
        expect([id, FitFactory.id.value], [FitFactory.id, 'fit']);
      },
    );

    test('should_give_the_match_no_randomness_when_any_seed_is_given', () {
      // Rule: FIT-03.
      // Arrange
      final factory = FitFactory(smallLevel(), const HexGeometry());

      // Act
      final first = initialStateOf(factory, 1);
      final second = initialStateOf(factory, 99);

      // Assert: no generator, and the same pieces whatever the seed.
      expect(first.random, isA<NoRandom>());
      expect(second.random, isA<NoRandom>());
      expect(second.tray.pieces, first.tray.pieces);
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
      final session = _engine(FakeClock());

      // Act
      session.play(FitPlacement(1, HexCoord(1, 0)));

      // Assert
      expect(session.state.board.at(const HexCoord(2, 0)), const PieceId(1));
    });
  });
}
