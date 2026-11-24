import 'package:adapters/presenters/fit/fit_view_model.dart';
import 'package:adapters/presenters/fit/fit_view_model_mapper.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/repositories/in_memory_progress_repository.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/redo_move_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:application/use_cases/undo_move_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/fit/star_brackets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/screens/fit_screen.dart';
import 'package:hexablock/widgets/draggable_piece.dart';

/// A clock that never moves, so every win is in time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

const _geometry = HexGeometry();

/// A straight piece of [length] cells along q, filled with [id].
Piece<PieceId> _line(int id, int length) => Piece<PieceId>(
  ShapeComposite([for (var q = 0; q < length; q++) ShapeCell(HexCoord(q, 0))]),
  PieceId(id),
);

/// Two rows of two cells, filled by two lines of two.
final _level = FitLevel(
  id: LevelId('screen-test'),
  figure: const [
    HexCoord(0, 0),
    HexCoord(1, 0),
    HexCoord(0, 1),
    HexCoord(1, 1),
  ],
  pieces: [_line(0, 2), _line(1, 2)],
  brackets: StarBrackets(
    minimumMoves: 2,
    secondMoveLimit: 4,
    firstTimeLimit: const Duration(seconds: 30),
    secondTimeLimit: const Duration(seconds: 60),
  ),
);

/// Opens the screen on [_level] and gives back its presenter, to play
/// placements as a drop would.
Future<
  MatchPresenter<
    PieceId,
    FitPlacement,
    FitState,
    UndoableGameSession<PieceId, FitPlacement, FitState>,
    FitViewModel
  >
>
_openScreen(WidgetTester tester) async {
  late MatchPresenter<
    PieceId,
    FitPlacement,
    FitState,
    UndoableGameSession<PieceId, FitPlacement, FitState>,
    FitViewModel
  >
  presenter;
  final factory = FitFactory(_level, _geometry);
  await tester.pumpWidget(
    MaterialApp(
      home: FitScreen(
        title: 'Level 1',
        startMatch: (view) async => presenter = await MatchPresenter.start(
          startGame: () => StartGameUseCase(
            factory,
            _FakeClock(),
          ).execute(const StartGameRequest(seed: 0)),
          applyMove: ApplyMoveUseCase<PieceId, FitPlacement, FitState>(),
          pause: PauseGameUseCase(),
          resume: ResumeGameUseCase(),
          saveProgress: SaveProgressUseCase(
            InMemoryProgressRepository(),
            factory.gameId,
            factory.createProgressModel(),
          ),
          mapper: FitViewModelMapper(
            const HexBoardLayout(),
            turns: _geometry.directions.length,
          ),
          view: view,
        ),
        undo: (session) => const UndoMoveUseCase().execute(session),
        redo: (session) => const RedoMoveUseCase().execute(session),
        nextLabel: 'Next level',
        onNext: () {},
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return presenter;
}

void main() {
  group('FitScreen', () {
    testWidgets('should_show_the_figure_and_the_pieces_when_the_level_starts', (
      tester,
    ) async {
      // Rule: FIT-01, FIT-04.
      // Arrange
      // Act
      await _openScreen(tester);

      // Assert
      expect(
        [
          find.byKey(const Key('board')).evaluate().length,
          find.byKey(const Key('tray-slot-0')).evaluate().length,
          find.byKey(const Key('tray-slot-1')).evaluate().length,
        ],
        [1, 1, 1],
      );
    });

    testWidgets('should_turn_the_piece_when_a_rotate_button_is_pressed', (
      tester,
    ) async {
      // Rule: FIT-06.
      // Arrange
      await _openScreen(tester);
      List<Object> shown() => tester
          .widget<DraggablePiece>(find.byKey(const Key('tray-slot-0')))
          .piece
          .cells
          .map((cell) => cell.coord)
          .toList();
      final before = shown();

      // Act
      await tester.tap(find.byKey(const Key('turn-left-0')));
      await tester.pump();

      // Assert
      expect(shown(), isNot(before));
    });

    testWidgets('should_take_the_piece_back_when_undo_is_pressed', (
      tester,
    ) async {
      // Rule: FIT-09.
      // Arrange
      final presenter = await _openScreen(tester);
      await presenter.play(const FitPlacement(0, HexCoord(0, 0)));
      await tester.pump();

      // Act
      await tester.tap(find.byKey(const Key('undo')));
      await tester.pump();
      await tester.pump();

      // Assert
      expect(find.byKey(const Key('tray-slot-0')), findsOneWidget);
    });

    testWidgets('should_offer_the_next_level_with_the_stars_when_it_is_won', (
      tester,
    ) async {
      // Rule: FIT-07, FIT-14.
      // Arrange
      final presenter = await _openScreen(tester);

      // Act
      await presenter.play(const FitPlacement(0, HexCoord(0, 0)));
      await presenter.play(const FitPlacement(1, HexCoord(0, 1)));
      await tester.pumpAndSettle();

      // Assert
      expect(
        [
          find.text('Next level').evaluate().length,
          find.text('Stars: 3').evaluate().length,
        ],
        [1, 1],
      );
    });
  });
}
