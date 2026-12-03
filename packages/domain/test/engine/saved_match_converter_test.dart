import 'package:domain/board/board.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/board/fixed_board_builder.dart';
import 'package:domain/board/i_board_builder.dart';
import 'package:domain/capabilities/i_move_counted.dart';
import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_engine.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_match_timer.dart';
import 'package:domain/engine/i_move_counter.dart';
import 'package:domain/engine/saved_match.dart';
import 'package:domain/engine/saved_match_converter.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/shared/fixed_piece_source.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/high_score_progress.dart';
import 'package:domain/shared/i_game_variant_factory.dart';
import 'package:domain/shared/i_piece_source.dart';
import 'package:domain/shared/i_progress_model.dart';
import 'package:domain/shared/i_scoring_policy.dart';
import 'package:test/test.dart';

import '../support/match_support.dart';
import '../support/test_shapes.dart';
import 'fake_game.dart';

typedef _FakeSession =
    UndoableGameSession<FakeCell, int, FakeState, IDomainEvent>;

/// The fake game as a variant with undo: its state draws one number from a
/// seeded generator per move, so a restored match must keep the generator.
final class _FakeUndoableFactory
    implements
        IGameVariantFactory<
          FakeCell,
          int,
          FakeCell,
          FakeState,
          IDomainEvent,
          _FakeSession
        > {
  @override
  GameId get gameId => const GameId('fake');

  @override
  IBoardBuilder<FakeCell> createBoardBuilder() => FixedBoardBuilder<FakeCell>(
    const HexGeometry(),
    TestShapes.hexagon(1).cells,
  );

  @override
  IPieceSource<FakeCell> createPieceSource() =>
      FixedPieceSource<FakeCell>(const []);

  @override
  IScoringPolicy<FakeState> createScoringPolicy(
    IMoveCounted moves,
    ITimed time,
  ) => _FakeCounterScoring();

  @override
  IGameRules<FakeCell, int, FakeState, IDomainEvent> createRules(
    IScoringPolicy<FakeState> scoring,
    IMoveCounted moves,
    ITimed time,
  ) => FakeRules(null, scoring);

  @override
  FakeState createInitialState(
    Board<FakeCell> board,
    IPieceSource<FakeCell> pieces,
    int seed,
  ) => FakeState(board: board, random: SeededRandom(seed));

  @override
  _FakeSession createSession(
    IGameEngine<FakeCell, int, FakeState, IDomainEvent> engine,
    IMatchState<FakeCell, int, FakeState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
  }) => _FakeSession(
    engine,
    initial,
    moveCounter: moveCounter,
    timer: timer,
    history: CommandHistory(),
  );

  @override
  IProgressModel createProgressModel() => const HighScoreProgress();
}

/// One point per unit the counter moves.
final class _FakeCounterScoring implements IScoringPolicy<FakeState> {
  @override
  int pointsFor(FakeState before, FakeState after) =>
      (after.counter - before.counter).abs();
}

final _factory = _FakeUndoableFactory();

/// A started match of the fake game dealt from [seed], timed by [clock].
_FakeSession _startedMatch(FakeClock clock, {int seed = 11}) => sessionFor(
  _factory,
  (moves, time) => factoryRules(_factory, moves, time),
  initialStateOf(_factory, seed),
  clock: clock,
)..start();

SavedMatchConverter<
  FakeCell,
  int,
  FakeCell,
  FakeState,
  IDomainEvent,
  _FakeSession
>
_converter(FakeClock clock) =>
    SavedMatchConverter(_factory, clock, (session) => session.history);

/// What a test compares of a fake state: its counter, score and where its
/// generator stands.
List<int> _shape(FakeState state) => [
  state.counter,
  state.score,
  state.random.seed,
  state.random.step,
];

void main() {
  group('SavedMatchConverter', () {
    test('should_keep_one_state_and_no_move_when_the_history_is_empty', () {
      // Arrange
      final clock = FakeClock();
      final match = _startedMatch(clock);

      // Act
      final savedMatch = _converter(clock).capture(match);

      // Assert
      expect(
        [savedMatch.states.length, savedMatch.moves.length, savedMatch.done],
        [1, 0, 0],
      );
    });

    test('should_put_back_the_board_and_generator_when_restored', () {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final clock = FakeClock();
      final match = _startedMatch(clock)
        ..play(1)
        ..play(2);
      final converter = _converter(clock);

      // Act
      final restored = converter.restore(converter.capture(match));

      // Assert
      expect(_shape(restored.copyState()), _shape(match.copyState()));
    });

    test('should_keep_the_move_count_and_time_when_restored', () {
      // Arrange
      final clock = FakeClock();
      final match = _startedMatch(clock)..play(1);
      clock.time = const Duration(seconds: 30);
      match.play(2);
      final converter = _converter(clock);

      // Act
      final restored = converter.restore(converter.capture(match));

      // Assert
      expect(
        [restored.moves, restored.elapsed],
        [2, const Duration(seconds: 30)],
      );
    });

    test('should_start_paused_with_the_clock_stopped_when_unfinished', () {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final clock = FakeClock();
      final match = _startedMatch(clock)..play(1);
      final converter = _converter(clock);
      final restored = converter.restore(converter.capture(match));

      // Act
      clock.time = const Duration(minutes: 5);

      // Assert
      expect(restored.phase, MatchPhase.paused);
      expect(restored.elapsed, Duration.zero);
    });

    test('should_start_on_game_over_when_the_match_was_lost', () {
      // Rule: LIN-14, MRG-14.
      // Arrange
      final clock = FakeClock();
      final match = _startedMatch(clock)..play(-5);
      final converter = _converter(clock);

      // Act
      final restored = converter.restore(converter.capture(match));

      // Assert
      expect(restored.phase, MatchPhase.gameOver);
    });

    test('should_undo_and_redo_the_saved_moves_when_restored', () {
      // Rule: MRG-13.
      // Arrange
      final clock = FakeClock();
      final match = _startedMatch(clock)
        ..play(1)
        ..play(2)
        ..play(3)
        ..undo();
      final converter = _converter(clock);
      final restored = converter.restore(converter.capture(match))..resume();

      // Act
      final counters = <int>[];
      restored.redo();
      counters.add(restored.copyState().counter);
      for (var i = 0; i < 3; i++) {
        restored.undo();
        counters.add(restored.copyState().counter);
      }

      // Assert
      expect(counters, [6, 3, 1, 0]);
      expect(restored.canUndo, isFalse);
    });

    test('should_continue_like_the_original_when_restored_and_played_on', () {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final clock = FakeClock();
      final match = _startedMatch(clock)
        ..play(2)
        ..play(1);
      final converter = _converter(clock);
      final restored = converter.restore(converter.capture(match))..resume();

      // Act
      for (final move in [3, 1, 2]) {
        match.play(move);
        restored.play(move);
      }

      // Assert
      expect(_shape(restored.copyState()), _shape(match.copyState()));
      expect(restored.moves, match.moves);
    });

    test(
      'should_link_each_saved_point_to_the_next_when_play_goes_back_and_forth',
      () {
        // Rule: MRG-13. A command's after copy is the next command's
        // before copy, so the record keeps one state per move.
        // Arrange
        final clock = FakeClock();
        final match = _startedMatch(clock);
        final random = SeededRandom(5);
        for (var turn = 0; turn < 40; turn++) {
          switch (random.nextInt(4)) {
            case 0:
              match.undo();
            case 1:
              match.redo();
            default:
              match.play(1 + random.nextInt(2));
          }
        }
        final commands = [...match.history.done, ...match.history.undone];
        final opener = GameEngine<FakeCell, int, FakeState, IDomainEvent>(
          FakeRules(),
          FakeState(),
        );

        // Act
        final pairs = [
          for (var i = 0; i + 1 < commands.length; i++)
            [
              _shape((opener..restore(commands[i].after)).copyState()),
              _shape((opener..restore(commands[i + 1].before)).copyState()),
            ],
        ];

        // Assert
        expect(commands.length, greaterThan(5));
        for (final pair in pairs) {
          expect(pair.first, pair.last);
        }
      },
    );
  });

  group('SavedMatch', () {
    test('should_stand_at_the_done_state_when_read', () {
      // Arrange
      final savedMatch = SavedMatch<int, String>(
        states: ['s0', 's1', 's2'],
        moves: [1, 2],
        done: 1,
        phase: MatchPhase.paused,
        movesPlayed: 2,
        elapsed: Duration.zero,
      );

      // Act
      final current = savedMatch.current;

      // Assert
      expect(current, 's1');
    });

    test('should_throw_an_argument_error_when_states_do_not_match_moves', () {
      // Arrange / Act
      void create() => SavedMatch<int, String>(
        states: ['s0'],
        moves: [1],
        done: 0,
        phase: MatchPhase.paused,
        movesPlayed: 0,
        elapsed: Duration.zero,
      );

      // Assert
      expect(create, throwsArgumentError);
    });

    test('should_throw_an_argument_error_when_done_is_past_the_moves', () {
      // Arrange / Act
      void create() => SavedMatch<int, String>(
        states: ['s0', 's1'],
        moves: [1],
        done: 2,
        phase: MatchPhase.paused,
        movesPlayed: 0,
        elapsed: Duration.zero,
      );

      // Assert
      expect(create, throwsArgumentError);
    });
  });
}
