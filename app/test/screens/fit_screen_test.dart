import 'package:adapters/presenters/music_track.dart';
import 'package:adapters/presenters/cell_key.dart';
import 'package:application/use_cases/session_observers.dart';
import 'package:adapters/presenters/silent_audio.dart';
import 'package:adapters/presenters/fit/fit_choreographer.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'dart:async';
import 'dart:math';

import 'package:adapters/presenters/fit/fit_input.dart';
import 'package:adapters/presenters/fit/fit_input_mapper.dart';
import 'package:adapters/presenters/fit/fit_view_model_mapper.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/i_undo_controls.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/presenters/undo_controls.dart';
import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/read_elapsed_time_use_case.dart';
import 'package:application/use_cases/read_match_use_case.dart';
import 'package:application/use_cases/redo_move_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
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
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/game_entrance.dart';
import 'package:hexablock/screens/fit_screen.dart';
import 'package:hexablock/widgets/draggable_piece.dart';

/// The look with its visual effects off, so the floor stands still and a
/// test can wait for the screen to settle.
final GameTheme _still = GameTheme.neonArcade.withEffects(ValueNotifier(false));

/// A clock that never moves, so every win is in time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// A clock a test moves forward by hand.
final class _FakeManualClock implements IClock {
  Duration time = Duration.zero;

  @override
  Duration now() => time;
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

/// The key the view model gives the cell of [_level]'s figure at
/// [coord].
CellKey _cellOf(HexCoord coord) => CellKey(coord);

/// The controls of [_inner], except that a placement is accepted only once
/// [gate] completes, as when the device is slow to keep the match.
final class _FakeLateControls implements IUndoControls<FitInput> {
  _FakeLateControls(this._inner, this.gate);

  final IUndoControls<FitInput> _inner;
  final Completer<void> gate;

  @override
  Future<bool> play(FitInput input) async {
    await gate.future;
    return _inner.play(input);
  }

  @override
  Future<void> pause() => _inner.pause();

  @override
  Future<void> resume() => _inner.resume();

  @override
  Future<Duration> elapsed() => _inner.elapsed();

  @override
  Future<bool> restart() => _inner.restart();

  @override
  Future<bool> undo() => _inner.undo();

  @override
  Future<bool> redo() => _inner.redo();
}

/// The controls of [_inner], except that a placement fails, as a failing
/// save would.
final class _FakeFailingPlayControls implements IUndoControls<FitInput> {
  _FakeFailingPlayControls(this._inner);

  final IUndoControls<FitInput> _inner;

  @override
  Future<bool> play(FitInput input) async => throw StateError('disk full');

  @override
  Future<void> pause() => _inner.pause();

  @override
  Future<void> resume() => _inner.resume();

  @override
  Future<Duration> elapsed() => _inner.elapsed();

  @override
  Future<bool> restart() => _inner.restart();

  @override
  Future<bool> undo() => _inner.undo();

  @override
  Future<bool> redo() => _inner.redo();
}

/// The controls of [_inner], counting the pauses asked of them.
final class _FakePauseCountingControls implements IUndoControls<FitInput> {
  _FakePauseCountingControls(this._inner);

  final IUndoControls<FitInput> _inner;
  int pauses = 0;

  @override
  Future<bool> play(FitInput input) => _inner.play(input);

  @override
  Future<void> pause() {
    pauses++;
    return _inner.pause();
  }

  @override
  Future<void> resume() => _inner.resume();

  @override
  Future<Duration> elapsed() => _inner.elapsed();

  @override
  Future<bool> restart() => _inner.restart();

  @override
  Future<bool> undo() => _inner.undo();

  @override
  Future<bool> redo() => _inner.redo();
}

IUndoControls<FitInput> _unchanged(IUndoControls<FitInput> controls) =>
    controls;

/// Opens the screen on [level] and gives back its controls, to play
/// placements as a drop would; [wrap] gives the screen other controls than
/// the match's own, and a restart deals the level again only once
/// [beforeDeal] completes, as when the device is slow to keep the match;
/// [reduceMotion] stands for a phone set to reduce motion.
Future<IUndoControls<FitInput>> _openLevel(
  WidgetTester tester,
  FitLevel level,
  IClock clock, {
  IUndoControls<FitInput> Function(IUndoControls<FitInput> controls) wrap =
      _unchanged,
  Future<void> Function() beforeDeal = _atOnce,
  bool reduceMotion = false,
}) async {
  late IUndoControls<FitInput> controls;
  final factory = FitFactory(level, _geometry);
  final match =
      InMemoryActiveMatch<
        UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
      >();
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: FitScreen(
            look: _still,
            level: 1,
            startMatch: (view) async => controls = wrap(
              UndoControls(
                await MatchPresenter.start(
                  open: () => StartGameUseCase(
                    factory,
                    clock,
                    match,
                    SessionObservers(
                      turns: const <IObserver<IFitEvent>>[],
                      match: const [],
                      failures: const [],
                    ),
                  ).execute(const StartGameRequest(seed: 0)),
                  restart: () async {
                    await beforeDeal();
                    return StartGameUseCase(
                      factory,
                      clock,
                      match,
                      SessionObservers(
                        turns: const <IObserver<IFitEvent>>[],
                        match: const [],
                        failures: const [],
                      ),
                    ).execute(const StartGameRequest(seed: 0));
                  },
                  play:
                      ApplyMoveUseCase<
                        PieceId,
                        FitPlacement,
                        FitState,
                        IFitEvent
                      >(match),
                  pause: PauseGameUseCase(match),
                  resume: ResumeGameUseCase(match),
                  read:
                      ReadMatchUseCase<
                        PieceId,
                        FitPlacement,
                        FitState,
                        IFitEvent
                      >(match),
                  elapsed: ReadElapsedTimeUseCase(match),
                  inputMapper: const FitInputMapper(),
                  mapper: FitViewModelMapper(
                    const HexBoardLayout(),
                    turns: _geometry.directions.length,
                  ),
                  view: view,
                  beats: FitChoreographer(),
                  audio: const SilentAudio(),
                  music: const MusicTrack('test'),
                ),
                UndoMoveUseCase(match),
                RedoMoveUseCase(match),
              ),
            ),
            nextLabel: 'Next level',
            onNext: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  // The screen has entered: its tray has risen into place.
  await tester.pump(GameEntrance.length);
  return controls;
}

/// Waits for nothing.
Future<void> _atOnce() async {}

/// Opens the screen on [_level].
Future<IUndoControls<FitInput>> _openScreen(WidgetTester tester) =>
    _openLevel(tester, _level, _FakeClock());

/// One upright pair of cells, (0, 0) above (0, 1), filled by one line of
/// two that lies along q: it fits only once turned one step clockwise.
final _uprightLevel = FitLevel(
  id: LevelId('turn-test'),
  figure: const [HexCoord(0, 0), HexCoord(0, 1)],
  pieces: [_line(0, 2)],
  brackets: StarBrackets(
    minimumMoves: 1,
    secondMoveLimit: 2,
    firstTimeLimit: const Duration(seconds: 30),
    secondTimeLimit: const Duration(seconds: 60),
  ),
);

/// A row of seven cells, filled by seven single cells: as many pieces as
/// the largest bundled level has.
final _sevenPieceLevel = FitLevel(
  id: LevelId('seven-test'),
  figure: [for (var q = 0; q < 7; q++) HexCoord(q, 0)],
  pieces: [for (var id = 0; id < 7; id++) _line(id, 1)],
  brackets: StarBrackets(
    minimumMoves: 7,
    secondMoveLimit: 9,
    firstTimeLimit: const Duration(seconds: 30),
    secondTimeLimit: const Duration(seconds: 60),
  ),
);

/// Turns the tray to the page that holds [slot], three slots to a page.
Future<void> _showPageOf(WidgetTester tester, int slot) async {
  await tester.tap(find.byKey(Key('tray-page-${slot ~/ 3}')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Drags tray slot 0 and drops it with the finger on the center of the
/// upper cell of [_uprightLevel]'s board.
Future<void> _dropOnUpperCell(WidgetTester tester) async {
  // The board is the two hexagons' bounding box: 3 * sqrt(3) / 2 wide and
  // 3.5 tall in layout units, and the upper cell's center sits at
  // sqrt(3) / 2 from its left and 1 from its top.
  final board = tester.getRect(find.byKey(const Key('board')));
  final upperCell = board.topLeft + Offset(board.width / 3, board.height / 3.5);
  // The finger holds the piece below its middle, so it goes where the
  // piece's first cell lands on the upper cell; the dragged piece is drawn
  // at the board's scale.
  final scale = board.width / (3 * sqrt(3) / 2);
  final piece = tester
      .widget<DraggablePiece>(find.byKey(const Key('tray-slot-0')))
      .piece;
  final finger =
      upperCell +
      DraggablePiece.dragAnchor(piece, scale) -
      DraggablePiece.firstCellCenter(piece, scale);
  final gesture = await tester.startGesture(
    tester.getCenter(find.byKey(const Key('tray-slot-0'))),
  );
  await gesture.moveBy(const Offset(0, -20));
  await tester.pump();
  await gesture.moveTo(finger);
  await tester.pump();
  await gesture.up();
  await tester.pump();
  await tester.pump();
}

/// The heads-up display's counter keyed [key], showing [text].
Finder _counter(String key, String text) => find.byWidgetPredicate(
  (widget) => widget is Text && widget.key == Key(key) && widget.data == text,
);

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

    testWidgets('should_show_no_stars_when_the_level_is_being_played', (
      tester,
    ) async {
      // Rule: FIT-12.
      // Arrange
      // Act
      await _openScreen(tester);

      // Assert: a level gives its stars only once it is won.
      expect(find.byKey(const Key('stars')), findsNothing);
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
          .map((cell) => cell.center)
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
      final controls = await _openScreen(tester);
      await controls.play(FitInput(0, _cellOf(const HexCoord(0, 0)), 0));
      await tester.pump();

      // Act
      await tester.tap(find.byKey(const Key('undo')));
      await tester.pump();
      await tester.pump();

      // Assert
      expect(find.byKey(const Key('tray-slot-0')), findsOneWidget);
    });

    testWidgets(
      'should_offer_every_piece_on_its_page_without_overflow_when_a_narrow_level_has_seven',
      (tester) async {
        // Rule: FIT-04.
        // Arrange: a narrow phone, 320 by 640.
        tester.view.physicalSize = const Size(960, 1920);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await _openLevel(tester, _sevenPieceLevel, _FakeClock());

        // Act
        final shown = <int>[];
        for (var slot = 0; slot < 7; slot++) {
          await _showPageOf(tester, slot);
          shown.add(find.byKey(Key('tray-slot-$slot')).evaluate().length);
        }

        // Assert
        expect(shown, everyElement(1));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'should_show_every_piece_on_screen_when_a_short_phone_turns_the_pages',
      (tester) async {
        // Rule: FIT-04.
        // Arrange: a short phone, 360 by 420.
        tester.view.physicalSize = const Size(1080, 1260);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await _openLevel(tester, _sevenPieceLevel, _FakeClock());

        // Act
        final bottoms = <double>[];
        for (var slot = 0; slot < 7; slot++) {
          await _showPageOf(tester, slot);
          bottoms.add(
            tester.getRect(find.byKey(Key('tray-slot-$slot'))).bottom,
          );
        }

        // Assert: every slot ends above the bottom of the screen.
        expect(bottoms, everyElement(lessThanOrEqualTo(420)));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'should_keep_every_piece_in_a_square_when_the_phone_is_very_short',
      (tester) async {
        // Rule: FIT-04.
        // Arrange: a split screen, 360 by 300.
        tester.view.physicalSize = const Size(1080, 900);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await _openLevel(tester, _sevenPieceLevel, _FakeClock());

        // Act
        final widths = <double>[];
        for (var slot = 0; slot < 7; slot++) {
          await _showPageOf(tester, slot);
          widths.add(tester.getSize(find.byKey(Key('tray-slot-$slot'))).width);
        }

        // Assert
        expect(widths, everyElement(greaterThanOrEqualTo(40)));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'should_show_the_first_three_pieces_and_a_dot_per_page_when_a_level_has_seven',
      (tester) async {
        // Rule: FIT-04.
        // Arrange
        // Act
        await _openLevel(tester, _sevenPieceLevel, _FakeClock());

        // Assert
        expect(
          [
            for (var slot = 0; slot < 7; slot++)
              find.byKey(Key('tray-slot-$slot')).evaluate().length,
          ],
          [1, 1, 1, 0, 0, 0, 0],
        );
        expect(
          [
            for (var page = 0; page < 4; page++)
              find.byKey(Key('tray-page-$page')).evaluate().length,
          ],
          [1, 1, 1, 0],
        );
      },
    );

    testWidgets(
      'should_show_the_tapped_page_when_a_dot_is_tapped_and_motion_is_reduced',
      (tester) async {
        // Rule: FIT-04.
        // Arrange
        await _openLevel(
          tester,
          _sevenPieceLevel,
          _FakeClock(),
          reduceMotion: true,
        );

        // Act
        await tester.tap(find.byKey(const Key('tray-page-1')));
        await tester.pump();

        // Assert: the second page's first piece is shown at once.
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('tray-slot-3')), findsOneWidget);
      },
    );

    testWidgets('should_pick_up_a_piece_soon_after_the_tray_page_is_swiped', (
      tester,
    ) async {
      // Rule: FIT-04.
      // Arrange: a swipe to the second page, 300 ms of frames ago.
      await _openLevel(tester, _sevenPieceLevel, _FakeClock());
      await tester.fling(find.byType(PageView), const Offset(-200, 0), 1000);
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      // Act
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('tray-slot-3'))),
      );
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();

      // Assert: the piece is lifted, dimmed in its slot.
      expect(
        find.descendant(
          of: find.byKey(const Key('tray-slot-3')),
          matching: find.byWidgetPredicate(
            (widget) => widget is Opacity && widget.opacity == 0.3,
          ),
        ),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('should_give_the_turn_buttons_a_touch_target_when_drawn', (
      tester,
    ) async {
      // Arrange
      // Act
      await _openScreen(tester);

      // Assert: Material's smallest touch target is 48 by 48.
      final button = tester.getSize(find.byKey(const Key('turn-left-0')));
      expect(button.height, greaterThanOrEqualTo(48));
    });

    testWidgets('should_offer_the_next_level_with_the_stars_when_it_is_won', (
      tester,
    ) async {
      // Rule: FIT-07, FIT-14.
      // Arrange
      final controls = await _openScreen(tester);

      // Act
      await controls.play(FitInput(0, _cellOf(const HexCoord(0, 0)), 0));
      await controls.play(FitInput(1, _cellOf(const HexCoord(0, 1)), 0));
      await tester.pumpAndSettle();

      // Assert: the pop-up, over the figure, offers both.
      final popup = find.byKey(const Key('victory-overlay'));
      expect(
        [
          find
              .descendant(of: popup, matching: find.text('Next level'))
              .evaluate()
              .length,
          find
              .descendant(
                of: popup,
                matching: find.bySemanticsLabel('3 of 3 stars'),
              )
              .evaluate()
              .length,
        ],
        [1, 1],
      );
    });

    testWidgets('should_show_the_moves_and_the_time_when_the_level_is_won', (
      tester,
    ) async {
      // Rule: APP-07, FIT-10, FIT-11.
      // Arrange
      final controls = await _openScreen(tester);

      // Act
      await controls.play(FitInput(0, _cellOf(const HexCoord(0, 0)), 0));
      await controls.play(FitInput(1, _cellOf(const HexCoord(0, 1)), 0));
      await tester.pumpAndSettle();

      // Assert
      expect(
        [
          find
              .descendant(
                of: find.byKey(const Key('final-moves')),
                matching: find.text('2'),
              )
              .evaluate()
              .length,
          find
              .descendant(
                of: find.byKey(const Key('final-time')),
                matching: find.text('0:00'),
              )
              .evaluate()
              .length,
        ],
        [1, 1],
      );
    });

    testWidgets('should_show_the_moves_and_the_time_when_a_piece_is_placed', (
      tester,
    ) async {
      // Rule: FIT-10, FIT-11.
      // Arrange
      final controls = await _openScreen(tester);

      // Act
      await controls.play(FitInput(0, _cellOf(const HexCoord(0, 0)), 0));
      await tester.pump();

      // Assert
      expect(
        [
          _counter('moves', '1').evaluate().length,
          _counter('time', '0:00').evaluate().length,
        ],
        [1, 1],
      );
    });

    testWidgets('should_place_the_turned_piece_when_it_is_dropped', (
      tester,
    ) async {
      // Rule: FIT-05, FIT-06.
      // Arrange
      await _openLevel(tester, _uprightLevel, _FakeClock());
      await tester.tap(find.byKey(const Key('turn-right-0')));
      await tester.pump();

      // Act
      await _dropOnUpperCell(tester);
      await tester.pumpAndSettle();

      // Assert: the only piece fills the figure, so the level is won.
      expect(find.text('Next level'), findsOneWidget);
    });

    testWidgets('should_pause_nothing_when_a_won_level_closes', (tester) async {
      // Rule: FIT-11.
      // Arrange: the next level shares the match slot, so a pause from the
      // won level's closing screen would pause it.
      late _FakePauseCountingControls counter;
      await _openLevel(
        tester,
        _uprightLevel,
        _FakeClock(),
        wrap: (controls) => counter = _FakePauseCountingControls(controls),
      );
      await tester.tap(find.byKey(const Key('turn-right-0')));
      await tester.pump();
      await _dropOnUpperCell(tester);
      await tester.pumpAndSettle();

      // Act: the level's screen closes, as "Next level" closes it.
      await tester.pumpWidget(const SizedBox());
      await tester.pump();

      // Assert
      expect(counter.pauses, 0);
    });

    testWidgets('should_refuse_the_unturned_piece_when_it_does_not_fit', (
      tester,
    ) async {
      // Rule: FIT-05.
      // Arrange
      await _openLevel(tester, _uprightLevel, _FakeClock());

      // Act
      await _dropOnUpperCell(tester);
      await tester.pumpAndSettle();

      // Assert
      expect(find.byKey(const Key('tray-slot-0')), findsOneWidget);
    });

    testWidgets(
      'should_stop_the_clock_quietly_when_the_level_failed_to_start',
      (tester) async {
        // Rule: FIT-11.
        // Arrange
        await tester.pumpWidget(
          MaterialApp(
            home: FitScreen(
              look: _still,
              level: 1,
              startMatch: (view) async => throw StateError('no level'),
              nextLabel: 'Next level',
              onNext: () {},
            ),
          ),
        );

        // Act
        await tester.pump(const Duration(seconds: 3));

        // Assert: the screen says why, and the ticks raise nothing.
        expect(find.textContaining('no level'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('should_show_a_message_when_placing_a_piece_fails', (
      tester,
    ) async {
      // Rule: FIT-05.
      // Arrange
      await _openLevel(
        tester,
        _uprightLevel,
        _FakeClock(),
        wrap: _FakeFailingPlayControls.new,
      );

      // Act
      await _dropOnUpperCell(tester);
      await tester.pumpAndSettle();

      // Assert
      expect(
        find.textContaining('The piece could not be placed'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'should_not_fail_when_a_piece_is_placed_after_the_screen_closed',
      (tester) async {
        // Rule: FIT-05.
        // Arrange
        final gate = Completer<void>();
        await _openLevel(
          tester,
          _uprightLevel,
          _FakeClock(),
          wrap: (controls) => _FakeLateControls(controls, gate),
        );
        await tester.tap(find.byKey(const Key('turn-right-0')));
        await tester.pump();
        await _dropOnUpperCell(tester);
        await tester.pumpWidget(const MaterialApp(home: SizedBox()));

        // Act
        gate.complete();
        await tester.pump();
        await tester.pump();

        // Assert
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'should_play_the_level_from_the_start_when_restart_is_pressed',
      (tester) async {
        // Rule: FIT-10, FIT-11.
        // Arrange: a paused level with one piece placed.
        final controls = await _openScreen(tester);
        await controls.play(FitInput(0, _cellOf(const HexCoord(0, 0)), 0));
        await tester.pump();
        await tester.tap(find.byKey(const Key('pause')));
        await tester.pump();

        // Act
        await tester.tap(find.byKey(const Key('restart')));
        await tester.pump();
        await tester.pump();

        // Assert: the level shown starts again, and is being played.
        expect(
          [
            _counter('moves', '0').evaluate().length,
            find.byKey(const Key('pause')).evaluate().length,
          ],
          [1, 1],
        );
      },
    );

    testWidgets(
      'should_pause_the_restarted_level_when_the_app_is_hidden_meanwhile',
      (tester) async {
        // Rule: FIT-11.
        // Arrange: a paused level with one piece placed, whose restart the
        // player asks for.
        final dealing = Completer<void>();
        final controls = await _openLevel(
          tester,
          _level,
          _FakeClock(),
          beforeDeal: () => dealing.future,
        );
        await controls.play(FitInput(0, _cellOf(const HexCoord(0, 0)), 0));
        await tester.pump();
        await tester.tap(find.byKey(const Key('pause')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('restart')));
        addTearDown(
          () => tester.binding
            ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
            ..handleAppLifecycleStateChanged(AppLifecycleState.resumed),
        );

        // Act: the app is hidden before the level is dealt again.
        tester.binding
          ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
          ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        dealing.complete();
        await tester.pumpAndSettle();

        // Assert: the restarted level is shown, and paused.
        expect(
          [
            _counter('moves', '0').evaluate().length,
            find.byKey(const Key('resume')).evaluate().length,
          ],
          [1, 1],
        );
      },
    );

    testWidgets('should_pause_the_level_when_the_app_is_hidden', (
      tester,
    ) async {
      // Rule: FIT-11.
      // Arrange
      await _openLevel(tester, _level, _FakeManualClock());

      // Act: the app is hidden, and the player comes back.
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();

      // Assert
      expect(find.byKey(const Key('resume')), findsOneWidget);
    });

    testWidgets('should_tick_the_time_when_the_level_is_being_played', (
      tester,
    ) async {
      // Rule: FIT-11.
      // Arrange
      final clock = _FakeManualClock();
      await _openLevel(tester, _level, clock);

      // Act
      clock.time = const Duration(seconds: 65);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      // Assert
      expect(_counter('time', '1:05'), findsOneWidget);
    });

    testWidgets('should_redraw_only_the_time_when_the_clock_ticks', (
      tester,
    ) async {
      // Rule: FIT-11.
      // Arrange: the board's painter is made anew on every rebuild of the
      // match, so the same painter means the board was not rebuilt.
      final clock = _FakeManualClock();
      await _openLevel(tester, _level, clock);
      // The board's own layer comes first; the motions' layer is inside it.
      CustomPainter? boardPainter() => tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byKey(const Key('board')),
              matching: find.byType(CustomPaint),
            ),
          )
          .first
          .painter;
      final before = boardPainter();

      // Act
      clock.time = const Duration(seconds: 7);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      // Assert
      expect(
        [
          identical(boardPainter(), before),
          _counter('time', '0:07').evaluate().length,
        ],
        [true, 1],
      );
    });
    testWidgets('should_leave_a_margin_beside_the_board_when_it_is_drawn', (
      tester,
    ) async {
      // Arrange
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      // Act
      await _openScreen(tester);

      // Assert: the board never touches the screen's sides.
      final board = tester.getRect(find.byKey(const Key('board')));
      expect([board.left, 360 - board.right], everyElement(greaterThan(8)));
    });

    testWidgets('should_keep_the_other_pieces_still_when_a_piece_is_turned', (
      tester,
    ) async {
      // Rule: FIT-06.
      // Arrange: a line of two lies flat and turns into a taller piece.
      await _openScreen(tester);
      final before = tester.getCenter(find.byKey(const Key('tray-slot-1')));

      // Act
      await tester.tap(find.byKey(const Key('turn-left-0')));
      await tester.pump();

      // Assert
      expect(tester.getCenter(find.byKey(const Key('tray-slot-1'))), before);
    });
  });
}
