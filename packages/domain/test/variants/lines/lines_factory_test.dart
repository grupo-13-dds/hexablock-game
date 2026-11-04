import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_config.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:test/test.dart';

import 'lines_helpers.dart';

final class _Recorder implements IDomainEventListener {
  final List<IDomainEvent> events = [];

  @override
  void onEvent(IDomainEvent event) => events.add(event);
}

GameEngine<Color, PlacePiece, LinesState> _engineFor(
  LinesFactory factory,
  LinesState initial,
  _Recorder recorder,
) {
  final engine = GameEngine<Color, PlacePiece, LinesState>(
    factory.createRules(),
    initial,
    initial: const MenuState<PlacePiece>(),
    history: factory.createHistory(),
  )..subscribe(recorder);
  engine.start();
  return engine;
}

void main() {
  // Single-cell catalog: every tray is three single cells, so the game is
  // deterministic whatever the seed. Radius 2 gives 19 cells and rows of 3-5.
  final singles = LinesConfig(radius: 2, catalog: [(single, 1)]);

  group('LinesConfig', () {
    final invalid = <String, LinesConfig Function()>{
      'an_empty_catalog': () => LinesConfig(catalog: []),
      'a_zero_weight': () => LinesConfig(catalog: [(single, 0)]),
      'a_negative_weight': () => LinesConfig(catalog: [(single, -1)]),
      'negative_points_per_cell': () => LinesConfig(pointsPerCell: -1),
      'negative_points_per_line': () => LinesConfig(pointsPerLine: -1),
      'a_streak_factor_below_one': () => LinesConfig(streakFactor: 0),
    };
    invalid.forEach((name, build) {
      test('should_reject_${name}_when_created', () {
        // Arrange / Act / Assert
        expect(build, throwsArgumentError);
      });
    });
  });

  group('LinesFactory', () {
    test('should_expose_the_lines_id_and_no_history_when_created', () {
      // Arrange
      final factory = LinesFactory();

      // Act
      final id = factory.gameId;

      // Assert
      expect(id.value, 'lines');
      expect(factory.createHistory(), isNull);
    });

    test('should_build_a_61_cell_board_and_a_full_tray_when_default', () {
      // Arrange
      final factory = LinesFactory();

      // Act
      final state = factory.createInitialState(7);

      // Assert (assignment: radius 4 = 61 cells, 3 pieces)
      expect(state.board.outline.size, 61);
      expect(state.board.cellCount, 0);
      expect(state.tray, hasLength(3));
      expect(state.tray.every((piece) => piece != null), isTrue);
    });

    test('should_deal_the_same_tray_when_the_seed_is_the_same', () {
      // Arrange
      final factory = LinesFactory();

      // Act
      final a = factory.createInitialState(99);
      final b = factory.createInitialState(99);

      // Assert
      expect(
        [for (final p in a.tray) p!.fill],
        [for (final p in b.tray) p!.fill],
      );
    });
  });

  group('A regular Hexa Lines game', () {
    test('should_end_with_the_expected_board_score_and_streak_when_played', () {
      // Arrange
      final factory = LinesFactory(singles);
      final recorder = _Recorder();
      final engine = _engineFor(
        factory,
        factory.createInitialState(42),
        recorder,
      );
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
      final accepted = [for (final move in script) engine.play(move)];

      // Assert
      final state = engine.state;
      expect(accepted, everyElement(isTrue));
      expect(state.score, 38);
      expect(state.streak, 0);
      expect(state.board.cellCount, 1);
      expect(state.board[const HexCoord(0, 0)], Color.red);
      expect(recorder.events.whereType<MatchLost>(), isEmpty);
    });
  });

  group('Hexa Lines edge cases', () {
    test('should_reject_without_changing_state_when_moves_are_invalid', () {
      // Arrange
      final factory = LinesFactory(singles);
      final recorder = _Recorder();
      final engine = _engineFor(
        factory,
        factory.createInitialState(42),
        recorder,
      );
      engine.play(const PlacePiece(0, HexCoord(0, 0)));
      final scoreBefore = engine.state.score;

      // Act
      final results = [
        engine.play(const PlacePiece(1, HexCoord(3, 0))), // outside
        engine.play(const PlacePiece(1, HexCoord(0, 0))), // filled
        engine.play(const PlacePiece(0, HexCoord(1, 0))), // used slot
        engine.play(const PlacePiece(5, HexCoord(1, 0))), // no such slot
      ];

      // Assert
      final state = engine.state;
      expect(results, everyElement(isFalse));
      expect(recorder.events.whereType<MoveRejected>(), hasLength(4));
      expect(state.score, scoreBefore);
      expect(state.board.cellCount, 1);
      expect(state.tray.where((piece) => piece == null), hasLength(1));
    });

    test('should_reach_game_over_and_publish_match_lost_when_nothing_fits', () {
      // Arrange: radius 1, tray of one two-cell piece. With (1,-1) and (0,1)
      // filled, placing it on (-1,0)-(0,0) leaves the empty cells (1,0),
      // (0,-1), (-1,1), none next to another, and no row is complete.
      final factory = LinesFactory(
        LinesConfig(radius: 1, traySize: 1, catalog: [(twoInLine, 1)]),
      );
      final initial = factory.createInitialState(5)
        ..board.place(const HexCoord(1, -1), Color.green)
        ..board.place(const HexCoord(0, 1), Color.green);
      final recorder = _Recorder();
      final engine = _engineFor(factory, initial, recorder);

      // Act
      final accepted = engine.play(const PlacePiece(0, HexCoord(-1, 0)));

      // Assert: score is the 2 cells placed.
      expect(accepted, isTrue);
      expect(engine.matchState, isA<GameOverState<PlacePiece>>());
      expect(recorder.events.whereType<MatchLost>().single.score, 2);
    });

    test('should_refuse_every_move_when_the_match_is_over', () {
      // Arrange
      final factory = LinesFactory(
        LinesConfig(radius: 1, traySize: 1, catalog: [(twoInLine, 1)]),
      );
      final initial = factory.createInitialState(5)
        ..board.place(const HexCoord(1, -1), Color.green)
        ..board.place(const HexCoord(0, 1), Color.green);
      final engine = _engineFor(factory, initial, _Recorder());
      engine.play(const PlacePiece(0, HexCoord(-1, 0)));

      // Act
      final accepted = engine.play(const PlacePiece(0, HexCoord(0, -1)));

      // Assert
      expect(accepted, isFalse);
      expect(engine.state.score, 2);
    });
  });
}
