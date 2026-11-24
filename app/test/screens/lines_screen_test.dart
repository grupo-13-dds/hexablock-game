import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/lines/lines_view_model.dart';
import 'package:adapters/presenters/lines/lines_view_model_mapper.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/repositories/in_memory_progress_repository.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/lines/color.dart' as lines;
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/screens/lines_screen.dart';

/// A clock that never moves.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

const _game = LinesFactory(HexGeometry());

Future<MatchPresenter<lines.Color, PlacePiece, LinesState, LinesViewModel>>
_start(IMatchView<LinesViewModel> view) => MatchPresenter.start(
  startGame: StartGameUseCase(_game, _FakeClock()),
  seed: 3,
  applyMove: ApplyMoveUseCase<lines.Color, PlacePiece, LinesState>(),
  pause: PauseGameUseCase(),
  resume: ResumeGameUseCase(),
  saveProgress: SaveProgressUseCase(
    InMemoryProgressRepository(),
    _game.gameId,
    _game.createProgressModel(),
  ),
  mapper: const LinesViewModelMapper(HexBoardLayout()),
  view: view,
);

Future<void> _openScreen(WidgetTester tester) async {
  await tester.pumpWidget(MaterialApp(home: LinesScreen(startMatch: _start)));
  await tester.pump();
  await tester.pump();
}

void main() {
  group('LinesScreen', () {
    testWidgets(
      'should_show_the_board_and_three_pieces_when_the_match_starts',
      (tester) async {
        // Arrange
        // Act
        await _openScreen(tester);

        // Assert
        expect(
          [
            find.byKey(const Key('board')),
            find.byKey(const Key('tray-slot-0')),
            find.byKey(const Key('tray-slot-1')),
            find.byKey(const Key('tray-slot-2')),
            find.text('Score: 0'),
          ].every((finder) => finder.evaluate().length == 1),
          isTrue,
        );
      },
    );

    testWidgets('should_use_the_slot_when_its_piece_is_dropped_on_the_board', (
      tester,
    ) async {
      // Rule: LIN-02, LIN-04.
      // Arrange
      await _openScreen(tester);
      final from = tester.getCenter(find.byKey(const Key('tray-slot-0')));
      final to = tester.getCenter(find.byKey(const Key('board')));

      // Act
      final gesture = await tester.startGesture(from);
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
      await gesture.moveTo(to);
      await tester.pump();
      await gesture.up();
      await tester.pump();
      await tester.pump();

      // Assert
      expect(find.byKey(const Key('tray-slot-0-unavailable')), findsOneWidget);
    });

    testWidgets('should_show_the_match_paused_when_pause_is_pressed', (
      tester,
    ) async {
      // Arrange
      await _openScreen(tester);

      // Act
      await tester.tap(find.byKey(const Key('pause')));
      await tester.pump();
      await tester.pump();

      // Assert
      expect(find.text('Paused: resume'), findsOneWidget);
    });
  });
}
