import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/geometry/hex_axis.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/board/board.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/variants/lines/lines_rules.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/engine/level_id.dart';
import 'package:test/test.dart';

import '../../engine/fake_game.dart';
import '../../support/fake_repeating_piece_source.dart';
import '../../support/match_support.dart';
import '../../support/test_shapes.dart';
import 'lines_helpers.dart';

final class _FakeRecorder implements IDomainEventListener {
  final List<IDomainEvent> events = [];

  @override
  void onEvent(IDomainEvent event) => events.add(event);
}

/// The rules with the factory's scoring; the trays come from the state.
IGameRules<Color, PlacePiece, LinesState, ILinesEvent> _rules() => LinesRules(
  const LinesFactory(
    HexGeometry(),
  ).createScoringPolicy(FakeMoveCounter(), FakeTimed()),
  HexAxis.values,
);

/// A start state on a hexagon of [radius] dealing only [piece].
LinesState _startOver(
  Piece<Color> piece,
  IRandomSource random, {
  int radius = 2,
  int traySize = 3,
}) => LinesState.initial(
  board: Board<Color>(TestShapes.hexagon(radius), const HexGeometry()),
  pieces: FakeRepeatingPieceSource(piece),
  random: random,
  traySize: traySize,
);

/// A started session from the start [state] (by default [_startOver] with
/// [piece], so every tray deals only [piece]), drawing from a generator
/// seeded with 42.
GameSession<Color, PlacePiece, LinesState, ILinesEvent> _engineFor(
  Piece<Color> piece,
  _FakeRecorder recorder, {
  LinesState Function(IRandomSource random)? state,
}) {
  final random = SeededRandom(42);
  final session = sessionFor(
    const LinesFactory(HexGeometry()),
    (_, _) => _rules(),
    state?.call(random) ?? _startOver(piece, random),
  )..subscribe(recorder);
  session.start();
  return session;
}

void main() {
  group('LinesFactory', () {
    test('should_expose_the_lines_id_when_created', () {
      // Arrange
      final factory = LinesFactory(const HexGeometry());

      // Act
      final id = factory.gameId;

      // Assert
      expect(id.value, 'lines');
    });

    test('should_create_a_session_in_the_given_phase_when_asked_for_one', () {
      // Rule: PAT-01, PAT-12.
      // Arrange
      const factory = LinesFactory(HexGeometry());
      final timer = MatchTimer(FakeClock());

      // Act
      final session = factory.createSession(
        GameEngine(
          factory.createRules(
            factory.createScoringPolicy(MoveCounter(), timer),
            MoveCounter(),
            timer,
          ),
          initialStateOf(factory, 7),
        ),
        const PlayingState(),
        moveCounter: MoveCounter(),
        timer: timer,
      );

      // Assert
      expect(session.phase, MatchPhase.playing);
      expect(session.moves, 0);
    });

    test('should_build_a_61_cell_board_and_a_full_tray_when_default', () {
      // Rule: LIN-01, LIN-02.
      // Arrange
      final factory = LinesFactory(const HexGeometry());

      // Act
      final state = initialStateOf(factory, 7);

      // Assert (assignment: radius 4 = 61 cells, 3 pieces)
      expect(state.board.outline.size, 61);
      expect(state.board.cellCount, 0);
      expect(state.tray.pieces, hasLength(LinesRules.traySize));
      expect(state.tray.usedSlots, isEmpty);
    });

    test(
      'should_start_from_the_given_board_and_pieces_when_creating_the_initial_state',
      () {
        // Rule: PAT-01.
        // Arrange: the caller makes the parts, as the start code does.
        const factory = LinesFactory(HexGeometry());
        final board = factory.createBoardBuilder().build();
        final piece = factory.createPieceSource().next(SeededRandom(1));
        final pieces = FakeRepeatingPieceSource<Piece<Color>>(piece);

        // Act
        final state = factory.createInitialState(board, pieces, 7);

        // Assert: the first tray is dealt from the given source, on that board.
        expect(state.board.outline.size, board.outline.size);
        expect(state.tray.pieces, everyElement(piece));
      },
    );

    test('should_deal_the_same_tray_when_the_seed_is_the_same', () {
      // Rule: LIN-11.
      // Arrange
      final factory = LinesFactory(const HexGeometry());

      // Act
      final a = initialStateOf(factory, 99);
      final b = initialStateOf(factory, 99);

      // Assert
      expect(
        [for (final p in a.tray.pieces) p.fill],
        [for (final p in b.tray.pieces) p.fill],
      );
    });

    test('should_seed_the_match_generator_with_the_seed_when_it_starts', () {
      // Rule: LIN-11.
      // Arrange
      const factory = LinesFactory(HexGeometry());

      // Act
      final state = initialStateOf(factory, 99);

      // Assert: the match draws from a generator seeded with 99.
      expect(state.random.seed, 99);
    });
  });

  group('A regular Hexa Lines game', () {
    test('should_end_with_the_expected_board_score_and_streak_when_played', () {
      // Rule: LIN-05, LIN-06, LIN-07, LIN-08.
      // Arrange
      final recorder = _FakeRecorder();
      final session = _engineFor(single, recorder);
      const script = [
        PlacePiece(0, HexCoord(0, -2)), // +1, score 1
        PlacePiece(1, HexCoord(1, -2)), // +1, score 2
        PlacePiece(2, HexCoord(-2, 2)), // +1, score 3; tray refilled
        PlacePiece(0, HexCoord(-1, 2)), // +1, score 4
        // Completes row r=-2: 1 cell + 1 line x 10 x 1 = 11, streak 1 (no
        // multiplier below 2); score 15 and those 3 cells leave the board.
        PlacePiece(1, HexCoord(2, -2)),
        // Completes row r=2: base 11, streak 2 doubles it to 22; score 37,
        // board empty; tray refilled.
        PlacePiece(2, HexCoord(0, 2)),
        // No line: +1, streak back to 0; score 38.
        PlacePiece(0, HexCoord(0, 0)),
      ];

      // Act
      final accepted = [for (final move in script) session.play(move).accepted];

      // Assert
      final state = session.state;
      expect(accepted, everyElement(isTrue));
      expect(state.score, 38);
      expect(state.streak, 0);
      expect(state.board.cellCount, 1);
      expect(state.board.at(const HexCoord(0, 0)), Color.red);
      expect(recorder.events.whereType<MatchLost>(), isEmpty);
    });
  });

  group('Hexa Lines edge cases', () {
    test('should_reject_without_changing_state_when_moves_are_invalid', () {
      // Rule: LIN-04.
      // Arrange
      final recorder = _FakeRecorder();
      final session = _engineFor(single, recorder);
      session.play(PlacePiece(0, HexCoord(0, 0)));
      final scoreBefore = session.state.score;

      // Act
      final results = [
        session.play(PlacePiece(1, HexCoord(3, 0))).accepted, // outside
        session.play(PlacePiece(1, HexCoord(0, 0))).accepted, // filled
        session.play(PlacePiece(0, HexCoord(1, 0))).accepted, // used slot
        session.play(PlacePiece(5, HexCoord(1, 0))).accepted, // no such slot
      ];

      // Assert
      final state = session.state;
      expect(results, everyElement(isFalse));
      expect(recorder.events.whereType<MoveRejected>(), hasLength(4));
      expect(state.score, scoreBefore);
      expect(state.board.cellCount, 1);
      expect(state.tray.usedSlots, hasLength(1));
    });

    test('should_end_the_match_and_refuse_every_move_when_nothing_fits', () {
      // Rule: LIN-09.
      // Arrange: radius 1, tray of one two-cell piece. With (1,-1) and (0,1)
      // filled, placing it on (-1,0)-(0,0) leaves the empty cells (1,0),
      // (0,-1), (-1,1), none next to another, and no row is complete.
      final recorder = _FakeRecorder();
      final session = _engineFor(
        twoInLine,
        recorder,
        state: (random) => _startOver(twoInLine, random, radius: 1, traySize: 1)
          ..board.place(const HexCoord(1, -1), Color.green)
          ..board.place(const HexCoord(0, 1), Color.green),
      );

      // Act
      final losing = session.play(PlacePiece(0, HexCoord(-1, 0))).accepted;
      final afterwards = session.play(PlacePiece(0, HexCoord(0, -1))).accepted;

      // Assert: the losing move counts, the one after it is refused.
      expect(losing, isTrue);
      expect(session.phase, MatchPhase.gameOver);
      final result = recorder.events.whereType<MatchLost>().single.result;
      expect(result.score, 2);
      expect(result.won, isFalse);
      expect(result.levelId, LevelId.none);
      expect(afterwards, isFalse);
      expect(session.state.score, 2);
    });
  });

  group('Hexa Lines undo (assignment §1.5: no undo)', () {
    test('should_offer_no_undo_when_a_lines_match_is_assembled', () {
      // Rule: LIN-10, SOL-01.
      // Arrange / Act: a match assembled only from the factory's products,
      // the same path every variant takes.
      final session = startMatch(const LinesFactory(HexGeometry()), seed: 7);

      // Assert: Lines' session has no undo or redo request at all.
      expect(session, isNot(isA<IUndoable>()));
    });
  });
}
