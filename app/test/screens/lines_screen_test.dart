import 'package:adapters/presenters/music_track.dart';
import 'package:application/use_cases/session_observers.dart';
import 'package:adapters/presenters/high_score/i_high_score_view.dart';
import 'package:adapters/presenters/i_board_motion.dart';
import 'package:adapters/presenters/silent_audio.dart';
import 'package:adapters/presenters/lines/lines_choreographer.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/i_match_controls.dart';
import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/lines/lines_input.dart';
import 'package:adapters/presenters/lines/lines_input_mapper.dart';
import 'package:adapters/presenters/lines/lines_view_model.dart';
import 'package:adapters/presenters/lines/lines_view_model_mapper.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/presenters/phase_view.dart';
import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/read_elapsed_time_use_case.dart';
import 'package:application/use_cases/read_match_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/screens/lines_screen.dart';
import 'package:hexablock/widgets/board_painter.dart';

/// The look with its visual effects off, so the floor stands still and a
/// test can wait for the screen to settle.
final GameTheme _still = GameTheme.neonArcade.withEffects(ValueNotifier(false));

/// A clock that never moves.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// Shows each view model on the screen and keeps the last one, so a test
/// can pick its next move from what the screen was shown.
final class _FakeRecordingView implements IMatchView<LinesViewModel> {
  @override
  bool get isOpen => true;

  final List<IBoardMotion> played = [];

  @override
  Future<void> play(IBoardMotion motion) async => played.add(motion);

  _FakeRecordingView(this._screen);

  final IMatchView<LinesViewModel> _screen;

  late LinesViewModel last;

  @override
  void show(LinesViewModel viewModel) {
    last = viewModel;
    _screen.show(viewModel);
  }
}

/// Shows the screen only a lost match, as when a kept match reopens on its
/// game-over board, and keeps the last view model it was given.
final class _FakeLostOnlyView implements IMatchView<LinesViewModel> {
  @override
  bool get isOpen => true;

  _FakeLostOnlyView(this._screen);

  final IMatchView<LinesViewModel> _screen;

  late LinesViewModel last;

  @override
  Future<void> play(IBoardMotion motion) async {}

  @override
  void show(LinesViewModel viewModel) {
    last = viewModel;
    if (viewModel.phase == PhaseView.lost) _screen.show(viewModel);
  }
}

/// The controls of [_inner], except that restarting and pausing fail, as
/// they do when the device cannot keep the match.
final class _FakeFailingControls implements IMatchControls<LinesInput> {
  _FakeFailingControls(this._inner);

  final IMatchControls<LinesInput> _inner;

  @override
  Future<bool> play(LinesInput input) => _inner.play(input);

  @override
  Future<void> pause() async => throw StateError('disk full');

  @override
  Future<void> resume() => _inner.resume();

  @override
  Future<Duration> elapsed() => _inner.elapsed();

  @override
  Future<bool> restart() async => throw StateError('disk full');
}

/// The controls of [_inner], except that playing and resuming fail, as they
/// do when the device cannot keep the match.
final class _FakeFailingMoveControls implements IMatchControls<LinesInput> {
  _FakeFailingMoveControls(this._inner);

  final IMatchControls<LinesInput> _inner;

  @override
  Future<bool> play(LinesInput input) async => throw StateError('disk full');

  @override
  Future<void> pause() => _inner.pause();

  @override
  Future<void> resume() async => throw StateError('disk full');

  @override
  Future<Duration> elapsed() => _inner.elapsed();

  @override
  Future<bool> restart() => _inner.restart();
}

/// Opens the screen on a match whose play and resume fail.
Future<void> _openFailingScreen(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: LinesScreen(
        look: _still,
        showBest: _noBest,
        startMatch: (view) async =>
            _FakeFailingMoveControls(await _start(view)),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

const _game = LinesFactory(HexGeometry());

/// More moves than any Lines match on this board can last.
const _moveLimit = 500;

Future<MatchPresenter<LinesInput, PlacePiece, LinesState, LinesViewModel>>
_start(IMatchView<LinesViewModel> view) {
  final match =
      InMemoryActiveMatch<
        GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
      >();
  // Wired as main wires it: the choreographer hears every move.
  final choreographer = LinesChoreographer();
  return MatchPresenter.start(
    open: () => StartGameUseCase(
      _game,
      _FakeClock(),
      match,
      SessionObservers(
        turns: [choreographer],
        match: const [],
        failures: const [],
      ),
    ).execute(const StartGameRequest(seed: 3)),
    restart: () => StartGameUseCase(
      _game,
      _FakeClock(),
      match,
      SessionObservers(
        turns: [choreographer],
        match: const [],
        failures: const [],
      ),
    ).execute(const StartGameRequest(seed: 3)),
    play: ApplyMoveUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
      match,
    ),
    pause: PauseGameUseCase(match),
    resume: ResumeGameUseCase(match),
    read: ReadMatchUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
      match,
    ),
    elapsed: ReadElapsedTimeUseCase(match),
    inputMapper: const LinesInputMapper(),
    mapper: const LinesViewModelMapper(HexBoardLayout()),
    view: view,
    beats: choreographer,
    audio: const SilentAudio(),
    music: const MusicTrack('test'),
  );
}

/// Plays the first placement the shown board accepts; whether one was found.
Future<bool> _playFirstLegalMove(
  MatchPresenter<LinesInput, PlacePiece, LinesState, LinesViewModel> presenter,
  LinesViewModel shown,
) async {
  for (var slot = 0; slot < shown.tray.length; slot++) {
    if (shown.usedSlots.contains(slot)) continue;
    for (final cell in shown.cells) {
      if (await presenter.play(LinesInput(slot, cell.key))) return true;
    }
  }
  return false;
}

/// Opens the screen, phone set to reduce motion or not, and plays its match
/// until it is lost, without drawing a frame.
Future<void> _loseMatch(
  WidgetTester tester, {
  bool reduceMotion = false,
}) async {
  late _FakeRecordingView recorder;
  late MatchPresenter<LinesInput, PlacePiece, LinesState, LinesViewModel>
  presenter;
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: LinesScreen(
          look: _still,
          showBest: _noBest,
          startMatch: (view) async {
            recorder = _FakeRecordingView(view);
            return presenter = await _start(recorder);
          },
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  for (
    var played = 0;
    recorder.last.phase == PhaseView.playing && played < _moveLimit;
    played++
  ) {
    if (!await _playFirstLegalMove(presenter, recorder.last)) break;
  }
}

Future<void> _openScreen(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: LinesScreen(look: _still, showBest: _noBest, startMatch: _start),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// Shows the screen every view model with [streak] turns in a row that
/// cleared lines, as after a run of clearing turns.
final class _FakeStreakView implements IMatchView<LinesViewModel> {
  @override
  bool get isOpen => true;

  _FakeStreakView(this._screen, this.streak);

  final IMatchView<LinesViewModel> _screen;

  final int streak;

  @override
  Future<void> play(IBoardMotion motion) => _screen.play(motion);

  @override
  void show(LinesViewModel viewModel) => _screen.show(
    LinesViewModel(
      cells: viewModel.cells,
      fills: viewModel.fills,
      tray: viewModel.tray,
      usedSlots: viewModel.usedSlots,
      score: viewModel.score,
      streak: streak,
      elapsed: viewModel.elapsed,
      phase: viewModel.phase,
    ),
  );
}

/// Opens the screen on a match shown with a streak of [streak].
Future<void> _openWithStreak(WidgetTester tester, int streak) async {
  await tester.pumpWidget(
    MaterialApp(
      home: LinesScreen(
        look: _still,
        showBest: _noBest,
        startMatch: (view) => _start(_FakeStreakView(view, streak)),
      ),
    ),
  );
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
        expect(find.byKey(const Key('board')), findsOneWidget);
        expect(find.byKey(const Key('tray-slot-0')), findsOneWidget);
        expect(find.byKey(const Key('tray-slot-1')), findsOneWidget);
        expect(find.byKey(const Key('tray-slot-2')), findsOneWidget);
        expect(tester.widget<Text>(find.byKey(const Key('score'))).data, '0');
      },
    );

    testWidgets('should_show_the_streak_when_turns_in_a_row_cleared_lines', (
      tester,
    ) async {
      // Rule: LIN-08.
      // Arrange
      // Act
      await _openWithStreak(tester, 2);

      // Assert
      expect(
        find.descendant(
          of: find.byKey(const Key('streak')),
          matching: find.text('Streak 2'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('should_hide_the_streak_when_the_last_turn_cleared_nothing', (
      tester,
    ) async {
      // Rule: LIN-08.
      // Arrange
      // Act
      await _openWithStreak(tester, 0);

      // Assert
      expect(find.byKey(const Key('streak')), findsNothing);
    });

    testWidgets('should_show_the_playing_time_when_the_match_starts', (
      tester,
    ) async {
      // Rule: TST-06.
      // Arrange
      // Act
      await _openScreen(tester);

      // Assert
      expect(find.text('Time: 0:00'), findsOneWidget);
    });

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
      await tester.pumpAndSettle();

      // Assert
      expect(find.byKey(const Key('tray-slot-0-unavailable')), findsOneWidget);
    });

    testWidgets(
      'should_keep_the_other_pieces_still_when_a_piece_leaves_the_tray',
      (tester) async {
        // Rule: LIN-02.
        // Arrange
        await _openScreen(tester);
        final before = [
          tester.getRect(find.byKey(const Key('tray-slot-1'))),
          tester.getRect(find.byKey(const Key('tray-slot-2'))),
        ];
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
        expect([
          tester.getRect(find.byKey(const Key('tray-slot-1'))),
          tester.getRect(find.byKey(const Key('tray-slot-2'))),
        ], before);
      },
    );

    testWidgets(
      'should_give_every_piece_the_same_drag_area_when_the_tray_is_shown',
      (tester) async {
        // Rule: LIN-02.
        // Arrange
        // Act
        await _openScreen(tester);

        // Assert
        final areas = [
          for (var slot = 0; slot < 3; slot++)
            tester.getSize(find.byKey(Key('tray-slot-$slot'))),
        ];
        expect(areas, everyElement(areas.first));
        expect(areas.first.shortestSide, greaterThanOrEqualTo(64));
      },
    );

    testWidgets('should_deal_a_playing_match_when_retry_is_pressed', (
      tester,
    ) async {
      // Rule: LIN-14.
      // Arrange: a lost match on its defeat pop-up.
      late _FakeRecordingView recorder;
      late MatchPresenter<LinesInput, PlacePiece, LinesState, LinesViewModel>
      presenter;
      await tester.pumpWidget(
        MaterialApp(
          home: LinesScreen(
            look: _still,
            showBest: _noBest,
            startMatch: (view) async {
              recorder = _FakeRecordingView(view);
              return presenter = await _start(recorder);
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      for (
        var played = 0;
        recorder.last.phase == PhaseView.playing && played < _moveLimit;
        played++
      ) {
        if (!await _playFirstLegalMove(presenter, recorder.last)) break;
      }
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byKey(const Key('retry')));
      await tester.pumpAndSettle();

      // Assert: the same screen shows a new match, playing.
      expect(recorder.last.phase, PhaseView.playing);
      expect(recorder.last.score, 0);
      expect(find.byKey(const Key('pause')), findsOneWidget);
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
      expect(find.byKey(const Key('pause-overlay')), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);
    });

    testWidgets(
      'should_deal_a_new_match_when_restart_is_pressed_while_paused',
      (tester) async {
        // Rule: TST-06.
        // Arrange
        await _openScreen(tester);
        await tester.tap(find.byKey(const Key('pause')));
        await tester.pump();
        await tester.pump();

        // Act
        await tester.tap(find.byKey(const Key('restart')));
        await tester.pumpAndSettle();

        // Assert: the overlay is gone and a new match plays.
        expect(find.byKey(const Key('pause-overlay')), findsNothing);
        expect(find.byKey(const Key('pause')), findsOneWidget);
      },
    );

    testWidgets('should_show_the_kept_best_score_when_the_screen_opens', (
      tester,
    ) async {
      // Rule: APP-04.
      // Arrange
      Future<void> best(IHighScoreView view) async => view.showBest(1200);

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: LinesScreen(look: _still, showBest: best, startMatch: _start),
        ),
      );
      await tester.pump();

      // Assert
      expect(tester.widget<Text>(find.byKey(const Key('best'))).data, '1,200');
    });

    testWidgets(
      'should_show_the_defeat_popup_over_the_board_when_the_match_is_lost',
      (tester) async {
        // Rule: LIN-09.
        // Arrange
        late _FakeRecordingView recorder;
        late MatchPresenter<LinesInput, PlacePiece, LinesState, LinesViewModel>
        presenter;
        await tester.pumpWidget(
          MaterialApp(
            home: LinesScreen(
              look: _still,
              showBest: _noBest,
              startMatch: (view) async {
                recorder = _FakeRecordingView(view);
                return presenter = await _start(recorder);
              },
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // Act
        for (
          var played = 0;
          recorder.last.phase == PhaseView.playing && played < _moveLimit;
          played++
        ) {
          if (!await _playFirstLegalMove(presenter, recorder.last)) break;
        }
        await tester.pumpAndSettle();

        // Assert: the pop-up is over the board, on the same screen.
        expect(
          [
            find.byKey(const Key('defeat-overlay')).evaluate().length,
            find.byKey(const Key('board')).evaluate().length,
          ],
          [1, 1],
        );
      },
    );

    testWidgets(
      'should_fill_the_board_before_the_popup_when_the_match_is_lost',
      (tester) async {
        // Rule: LIN-09.
        // Arrange
        await _loseMatch(tester);

        // Act: a quarter of the fill.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        final duringFill = find
            .byKey(const Key('defeat-overlay'))
            .evaluate()
            .length;
        await tester.pumpAndSettle();

        // Assert
        expect(
          [
            duringFill,
            find.byKey(const Key('defeat-overlay')).evaluate().length,
          ],
          [0, 1],
        );
      },
    );

    testWidgets('should_repaint_the_board_when_another_row_fills', (
      tester,
    ) async {
      // Rule: LIN-09.
      // Arrange
      await _loseMatch(tester);
      BoardPainter board() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<BoardPainter>()
          .single;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final early = board();

      // Act
      await tester.pump(const Duration(milliseconds: 300));
      final later = board();

      // Assert
      expect(later.shouldRepaint(early), isTrue);
      await tester.pumpAndSettle();
    });

    testWidgets('should_keep_the_board_when_the_fill_runs_within_one_row', (
      tester,
    ) async {
      // Rule: LIN-09.
      // Arrange: nine rows over 1.2 s, so a row fills every 133 ms.
      await _loseMatch(tester);
      BoardPainter board() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<BoardPainter>()
          .single;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final early = board();

      // Act
      await tester.pump(const Duration(milliseconds: 16));
      final later = board();

      // Assert
      expect(later.shouldRepaint(early), isFalse);
      await tester.pumpAndSettle();
    });

    testWidgets(
      'should_show_the_popup_at_once_when_a_kept_match_reopens_lost',
      (tester) async {
        // Rule: LIN-09, LIN-14.
        // Arrange: the match is lost before the screen is shown any of it.
        await tester.pumpWidget(
          MaterialApp(
            home: LinesScreen(
              look: _still,
              showBest: _noBest,
              startMatch: (view) async {
                final reopened = _FakeLostOnlyView(view);
                final presenter = await _start(reopened);
                for (
                  var played = 0;
                  reopened.last.phase == PhaseView.playing &&
                      played < _moveLimit;
                  played++
                ) {
                  if (!await _playFirstLegalMove(presenter, reopened.last)) {
                    break;
                  }
                }
                return presenter;
              },
            ),
          ),
        );
        await tester.pump();

        // Act
        await tester.pump();

        // Assert
        expect(find.byKey(const Key('defeat-overlay')), findsOneWidget);
      },
    );

    testWidgets('should_show_the_popup_at_once_when_reduce_motion_is_on', (
      tester,
    ) async {
      // Rule: LIN-09.
      // Arrange
      await _loseMatch(tester, reduceMotion: true);

      // Act
      await tester.pump();

      // Assert
      expect(find.byKey(const Key('defeat-overlay')), findsOneWidget);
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

    testWidgets('should_say_why_when_a_new_game_cannot_start', (tester) async {
      // Rule: LIN-14.
      // Arrange: a lost match on its defeat pop-up, whose restart fails.
      late _FakeRecordingView recorder;
      late MatchPresenter<LinesInput, PlacePiece, LinesState, LinesViewModel>
      presenter;
      await tester.pumpWidget(
        MaterialApp(
          home: LinesScreen(
            look: _still,
            showBest: _noBest,
            startMatch: (view) async {
              recorder = _FakeRecordingView(view);
              presenter = await _start(recorder);
              return _FakeFailingControls(presenter);
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      for (
        var played = 0;
        recorder.last.phase == PhaseView.playing && played < _moveLimit;
        played++
      ) {
        if (!await _playFirstLegalMove(presenter, recorder.last)) break;
      }
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byKey(const Key('retry')));
      await tester.pumpAndSettle();

      // Assert: the player is told, and can try again from the pop-up.
      expect(find.textContaining('disk full'), findsOneWidget);
      expect(find.byKey(const Key('retry')), findsOneWidget);
    });

    testWidgets('should_say_why_when_a_piece_cannot_be_placed', (tester) async {
      // Rule: LIN-02, LIN-04.
      // Arrange
      await _openFailingScreen(tester);
      final from = tester.getCenter(find.byKey(const Key('tray-slot-0')));
      final to = tester.getCenter(find.byKey(const Key('board')));

      // Act
      final gesture = await tester.startGesture(from);
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
      await gesture.moveTo(to);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('disk full'), findsOneWidget);
    });

    testWidgets('should_say_why_when_the_match_cannot_resume', (tester) async {
      // Rule: LIN-13.
      // Arrange
      await _openFailingScreen(tester);
      await tester.tap(find.byKey(const Key('pause')));
      await tester.pump();
      await tester.pump();

      // Act
      await tester.tap(find.byKey(const Key('resume')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('disk full'), findsOneWidget);
    });

    testWidgets('should_say_why_when_the_match_cannot_pause_on_hiding', (
      tester,
    ) async {
      // Rule: LIN-13.
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: LinesScreen(
            look: _still,
            showBest: _noBest,
            startMatch: (view) async =>
                _FakeFailingControls(await _start(view)),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      // Act: the app is hidden, which pauses, and the player comes back.
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('disk full'), findsOneWidget);
    });
  });
}

/// Shows no best score: these tests are about the match.
Future<void> _noBest(IHighScoreView view) async {}
