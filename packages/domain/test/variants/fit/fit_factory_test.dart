import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/states/victory_state.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

import '../../engine/fake_game.dart';
import 'fit_test_support.dart';

/// A started engine for [smallLevel], timed by [clock], as `main` would
/// assemble it from the factory.
GameEngine<PieceId, FitPlacement, FitState> _engine(
  FakeClock clock, {
  FakeRecordingListener? listener,
}) {
  final timer = MatchTimer(clock);
  final factory = FitFactory(smallLevel(), timer);
  final engine = GameEngine<PieceId, FitPlacement, FitState>(
    factory.createRules(),
    factory.createInitialState(1),
    initial: MenuState<PieceId, FitPlacement, FitState>(),
    history: factory.createHistory(),
    timer: timer,
  );
  if (listener != null) engine.subscribe(listener);
  return engine..start();
}

void _playAll(
  GameEngine<PieceId, FitPlacement, FitState> engine,
  List<FitPlacement> moves,
) {
  for (final move in moves) {
    expect(engine.play(move), isTrue, reason: '$move');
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
      expect(
        engine.matchState,
        isA<VictoryState<PieceId, FitPlacement, FitState>>(),
      );
      expect(engine.state.score, 3);
      expect(listener.events.whereType<MatchWon>().single.score, 3);
    });

    test('should_score_nothing_until_the_winning_turn', () {
      // Rule: FIT-14.
      // Arrange
      final engine = _engine(FakeClock());

      // Act
      _playAll(engine, solution.sublist(0, 3));

      // Assert
      expect(engine.state.score, 0);
    });

    test('should_keep_the_move_count_when_moves_are_undone_and_redone', () {
      // Rule: FIT-09, FIT-10.
      // Arrange
      final engine = _engine(FakeClock());
      _playAll(engine, solution.sublist(0, 3));

      // Act: undo and redo everything, then win; still 4 moves.
      for (var i = 0; i < 3; i++) {
        expect(engine.undo(), isTrue);
      }
      expect(engine.state.board.cellCount, 0);
      for (var i = 0; i < 3; i++) {
        expect(engine.redo(), isTrue);
      }
      _playAll(engine, [solution.last]);

      // Assert
      expect(engine.state.score, 3);
    });

    test('should_count_a_move_when_a_piece_is_placed_again_by_hand', () {
      // Rule: FIT-10, FIT-13.
      // Arrange
      final engine = _engine(FakeClock());
      _playAll(engine, [solution.first]);
      expect(engine.undo(), isTrue);

      // Act: 5 placements by hand, one over the minimum of 4.
      _playAll(engine, solution);

      // Assert
      expect(engine.state.score, 2);
    });

    test('should_lose_stars_to_moves_and_time_on_their_own', () {
      // Rule: FIT-13.
      // Arrange
      final clock = FakeClock();
      final engine = _engine(clock);
      _playAll(engine, [solution.first]);
      expect(engine.undo(), isTrue);
      clock.time = const Duration(seconds: 31);

      // Act: one star lost to moves (5 > 4), one to time (31 s > 30 s).
      _playAll(engine, solution);

      // Assert
      expect(engine.state.score, 1);
    });

    test('should_keep_one_star_when_moves_and_time_take_two_each', () {
      // Rule: FIT-12, FIT-13.
      // Arrange
      final clock = FakeClock();
      final engine = _engine(clock);
      for (var i = 0; i < 3; i++) {
        _playAll(engine, [solution.first]);
        expect(engine.undo(), isTrue);
      }
      clock.time = const Duration(seconds: 61);

      // Act: 7 moves (> 6) and 61 s (> 60 s).
      _playAll(engine, solution);

      // Assert
      expect(engine.state.score, 1);
    });

    test('should_lose_one_star_to_time_alone_when_moves_are_the_minimum', () {
      // Rule: FIT-13.
      // Arrange
      final clock = FakeClock();
      final engine = _engine(clock);
      _playAll(engine, solution.sublist(0, 3));
      clock.time = const Duration(seconds: 45);

      // Act
      _playAll(engine, [solution.last]);

      // Assert
      expect(engine.state.score, 2);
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

    test('should_refuse_a_level_whose_pieces_do_not_cover_the_figure', () {
      // Rule: FIT-02, FIT-07.
      // Arrange
      final factory = FitFactory(
        smallLevel(layout: '. . . . . . . .'),
        MatchTimer(FakeClock()),
      );

      // Act
      FitState create() => factory.createInitialState(1);

      // Assert
      expect(create, throwsArgumentError);
    });

    test('should_refuse_a_figure_with_anything_but_cells_and_holes', () {
      // Rule: FIT-01.
      // Arrange
      final factory = FitFactory(
        smallLevel(layout: '. x .'),
        MatchTimer(FakeClock()),
      );

      // Act
      FitState create() => factory.createInitialState(1);

      // Assert
      expect(create, throwsFormatException);
    });

    test('should_refuse_a_second_move_limit_below_the_minimum', () {
      // Rule: FIT-01.
      // Act
      FitLevel create() => FitLevel(
        id: 'bad',
        layout: smallFigure,
        pieces: [line(0, 1)],
        minimumMoves: 4,
        secondMoveLimit: 3,
        firstTimeLimit: Duration.zero,
        secondTimeLimit: Duration.zero,
      );

      // Assert
      expect(create, throwsArgumentError);
    });

    test('should_place_on_the_same_cells_when_the_anchor_is_the_same', () {
      // Rule: FIT-05.
      // Arrange
      final engine = _engine(FakeClock());

      // Act
      engine.play(const FitPlacement(1, HexCoord(1, 0)));

      // Assert
      expect(engine.state.board[const HexCoord(2, 0)], const PieceId(1));
    });
  });
}
