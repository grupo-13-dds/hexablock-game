import 'package:adapters/presenters/music_track.dart';
import 'package:application/use_cases/session_observers.dart';
import 'package:adapters/presenters/high_score/i_high_score_view.dart';
import 'package:adapters/presenters/i_board_motion.dart';
import 'package:adapters/presenters/silent_audio.dart';
import 'package:adapters/presenters/merge/merge_choreographer.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/i_undo_controls.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/presenters/merge/merge_input.dart';
import 'package:adapters/presenters/merge/merge_input_mapper.dart';
import 'package:adapters/presenters/merge/merge_view_model.dart';
import 'package:adapters/presenters/merge/merge_view_model_mapper.dart';
import 'package:adapters/presenters/phase_view.dart';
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
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/game_entrance.dart';
import 'package:hexablock/screens/merge_screen.dart';
import 'package:hexablock/widgets/board_painter.dart';

/// The look with its visual effects off, so the floor stands still and a
/// test can wait for the screen to settle.
final GameTheme _still = GameTheme.neonArcade.withEffects(ValueNotifier(false));

/// A clock that never moves.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// Shows each view model on the screen and counts them, so a test can tell
/// whether a move was accepted: the presenter shows nothing new for a
/// refused one.
final class _FakeCountingView implements IMatchView<MergeViewModel> {
  @override
  bool get isOpen => true;

  final List<IBoardMotion> played = [];

  @override
  Future<void> play(IBoardMotion motion) async => played.add(motion);

  _FakeCountingView(this._screen);

  final IMatchView<MergeViewModel> _screen;

  int shown = 0;

  /// The last view model shown.
  late MergeViewModel last;

  @override
  void show(MergeViewModel viewModel) {
    shown++;
    last = viewModel;
    _screen.show(viewModel);
  }
}

/// The controls of [_inner], except that pausing fails, as it does when
/// the device cannot keep the match.
final class _FakeFailingControls implements IUndoControls<MergeInput> {
  _FakeFailingControls(this._inner);

  final IUndoControls<MergeInput> _inner;

  @override
  Future<bool> play(MergeInput input) => _inner.play(input);

  @override
  Future<void> pause() async => throw StateError('disk full');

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

/// The controls of [_inner], except that restarting, resuming, undoing and
/// redoing fail, and so does playing when [playFails] is set, as they do
/// when the device cannot keep the match.
final class _FakeFailingMoveControls implements IUndoControls<MergeInput> {
  _FakeFailingMoveControls(this._inner, {this.playFails = false});

  final IUndoControls<MergeInput> _inner;
  final bool playFails;

  @override
  Future<bool> play(MergeInput input) async =>
      playFails ? throw StateError('disk full') : _inner.play(input);

  @override
  Future<void> pause() => _inner.pause();

  @override
  Future<void> resume() async => throw StateError('disk full');

  @override
  Future<Duration> elapsed() => _inner.elapsed();

  @override
  Future<bool> restart() async => throw StateError('disk full');

  @override
  Future<bool> undo() async => throw StateError('disk full');

  @override
  Future<bool> redo() async => throw StateError('disk full');
}

/// The controls of [_inner], recording each resume and restart, so a test
/// sees which one a pop-up's button asked for.
final class _FakeRecordingControls implements IUndoControls<MergeInput> {
  _FakeRecordingControls(this._inner);

  final IUndoControls<MergeInput> _inner;

  final List<String> asked = [];

  @override
  Future<bool> play(MergeInput input) => _inner.play(input);

  @override
  Future<void> pause() => _inner.pause();

  @override
  Future<void> resume() async => asked.add('resume');

  @override
  Future<Duration> elapsed() => _inner.elapsed();

  @override
  Future<bool> restart() async {
    asked.add('restart');
    return true;
  }

  @override
  Future<bool> undo() => _inner.undo();

  @override
  Future<bool> redo() => _inner.redo();
}

/// Opens the screen on its match shown won, and gives back the controls
/// that record what the victory pop-up asks for; with [resumeFails], the
/// screen's resume fails, as it does when the device cannot keep the match.
Future<_FakeRecordingControls> _openWonScreen(
  WidgetTester tester, {
  bool resumeFails = false,
}) async {
  late _FakeRecordingControls controls;
  final match =
      InMemoryActiveMatch<
        UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
      >();
  await tester.pumpWidget(
    MaterialApp(
      home: MergeScreen(
        look: _still,
        showBest: _noBest,
        startMatch: (view) async {
          final counter = _FakeCountingView(view);
          controls = _FakeRecordingControls(await _start(counter, match));
          final shown = counter.last;
          view.show(
            MergeViewModel(
              cells: shown.cells,
              tiles: shown.tiles,
              directions: shown.directions,
              score: 2048,
              elapsed: shown.elapsed,
              phase: PhaseView.won,
            ),
          );
          return resumeFails ? _FakeFailingMoveControls(controls) : controls;
        },
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return controls;
}

/// Opens the screen on a match whose controls [wrap] makes fail.
Future<_FakeCountingView> _openFailingScreen(
  WidgetTester tester,
  IUndoControls<MergeInput> Function(IUndoControls<MergeInput> inner) wrap,
) async {
  late _FakeCountingView counter;
  final match =
      InMemoryActiveMatch<
        UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
      >();
  await tester.pumpWidget(
    MaterialApp(
      home: MergeScreen(
        look: _still,
        showBest: _noBest,
        startMatch: (view) async =>
            wrap(await _start(counter = _FakeCountingView(view), match)),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return counter;
}

/// More slides than any Merge match on this board can last.
const _moveLimit = 5000;

const _geometry = HexGeometry();
const _game = MergeFactory(_geometry);

/// Starts a match as `main` wires Merge's, behind its undo controls.
Future<IUndoControls<MergeInput>> _start(
  IMatchView<MergeViewModel> view,
  InMemoryActiveMatch<
    UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
  >
  match,
) async => UndoControls(
  await MatchPresenter.start(
    open: () => StartGameUseCase(
      _game,
      _FakeClock(),
      match,
      SessionObservers(
        turns: const <IObserver<IMergeEvent>>[],
        match: const [],
        failures: const [],
      ),
    ).execute(const StartGameRequest(seed: 3)),
    restart: () => StartGameUseCase(
      _game,
      _FakeClock(),
      match,
      SessionObservers(
        turns: const <IObserver<IMergeEvent>>[],
        match: const [],
        failures: const [],
      ),
    ).execute(const StartGameRequest(seed: 3)),
    play: ApplyMoveUseCase<MergeTile, SlideMove, MergeState, IMergeEvent>(
      match,
    ),
    pause: PauseGameUseCase(match),
    resume: ResumeGameUseCase(match),
    read: ReadMatchUseCase<MergeTile, SlideMove, MergeState, IMergeEvent>(
      match,
    ),
    elapsed: ReadElapsedTimeUseCase(match),
    inputMapper: MergeInputMapper(_geometry.directions),
    mapper: MergeViewModelMapper(const HexBoardLayout(), _geometry.directions),
    view: view,
    beats: MergeChoreographer(),
    audio: const SilentAudio(),
    music: const MusicTrack('test'),
  ),
  UndoMoveUseCase(match),
  RedoMoveUseCase(match),
);

/// Opens the screen on a match counted by the view it gives back.
Future<_FakeCountingView> _openScreen(WidgetTester tester) async {
  late _FakeCountingView counter;
  final match =
      InMemoryActiveMatch<
        UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
      >();
  await tester.pumpWidget(
    MaterialApp(
      home: MergeScreen(
        look: _still,
        showBest: _noBest,
        startMatch: (view) => _start(counter = _FakeCountingView(view), match),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return counter;
}

/// The numbers the board paints on its tiles, one per tile, unsorted.
List<String> _tileNumbers(WidgetTester tester) {
  // The board's own layer comes first; the motions' layer is inside it.
  final board = tester
      .widgetList<CustomPaint>(
        find.descendant(
          of: find.byKey(const Key('board')),
          matching: find.byType(CustomPaint),
        ),
      )
      .first;
  final painter = board.painter as BoardPainter;
  return [
    for (final cell in painter.cells)
      if (painter.labelOf(cell.key).isNotEmpty) painter.labelOf(cell.key),
  ];
}

void main() {
  group('MergeScreen', () {
    testWidgets('should_show_the_board_and_two_tiles_when_the_match_starts', (
      tester,
    ) async {
      // Rule: MRG-01, MRG-06.
      // Arrange
      // Act
      await _openScreen(tester);

      // Assert
      expect(
        [
          find.byKey(const Key('board')).evaluate().length,
          _tileNumbers(tester).length,
          find.byKey(const Key('score')).evaluate().length,
        ],
        [1, 2, 1],
      );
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

    testWidgets('should_play_a_slide_when_the_board_is_swiped', (tester) async {
      // Rule: MRG-03.
      // Arrange
      final counter = await _openScreen(tester);

      // Act: seed 3's two starting tiles can slide left (west).
      await tester.drag(find.byKey(const Key('board')), const Offset(-200, 0));
      await tester.pump();
      await tester.pump();

      // Assert
      expect(counter.shown, 2);
    });

    testWidgets('should_play_a_slide_when_swiped_below_the_board', (
      tester,
    ) async {
      // Rule: MRG-03.
      // Arrange
      final counter = await _openScreen(tester);
      final board = tester.getRect(find.byKey(const Key('board')));

      // Act: start the swipe under the board, still on the screen.
      await tester.dragFrom(
        Offset(board.center.dx, board.bottom + 20),
        const Offset(-200, 0),
      );
      await tester.pump();
      await tester.pump();

      // Assert
      expect(counter.shown, 2);
    });

    testWidgets('should_play_nothing_when_the_swipe_is_too_short', (
      tester,
    ) async {
      // Arrange
      final counter = await _openScreen(tester);

      // Act
      await tester.drag(find.byKey(const Key('board')), const Offset(-5, 0));
      await tester.pump();
      await tester.pump();

      // Assert
      expect(counter.shown, 1);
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

    testWidgets('should_take_the_slide_back_when_undo_is_pressed', (
      tester,
    ) async {
      // Rule: MRG-10.
      // Arrange
      await _openScreen(tester);
      final before = _numbersShown(tester);
      await tester.drag(find.byKey(const Key('board')), const Offset(-200, 0));
      await tester.pump();
      await tester.pump();

      // Act
      await tester.tap(find.byKey(const Key('undo')));
      await tester.pump();
      await tester.pump();

      // Assert
      expect(_numbersShown(tester), before);
    });

    testWidgets('should_play_the_slide_again_when_redo_is_pressed', (
      tester,
    ) async {
      // Rule: MRG-10.
      // Arrange
      await _openScreen(tester);
      await tester.drag(find.byKey(const Key('board')), const Offset(-200, 0));
      await tester.pump();
      await tester.pump();
      final after = _numbersShown(tester);
      await tester.tap(find.byKey(const Key('undo')));
      await tester.pump();
      await tester.pump();

      // Act
      await tester.tap(find.byKey(const Key('redo')));
      await tester.pump();
      await tester.pump();

      // Assert
      expect(_numbersShown(tester), after);
    });
    testWidgets('should_keep_playing_the_match_when_keep_playing_is_pressed', (
      tester,
    ) async {
      // Rule: MRG-08.
      // Arrange
      final controls = await _openWonScreen(tester);

      // Act
      await tester.tap(find.byKey(const Key('victory-action')));
      await tester.pump();

      // Assert
      expect(controls.asked, ['resume']);
    });

    testWidgets('should_say_the_game_is_over_when_a_win_cannot_go_on', (
      tester,
    ) async {
      // Rule: MRG-08.
      // Arrange: the fake controls leave the match won, as a final win does.
      await _openWonScreen(tester);

      // Act
      await tester.tap(find.byKey(const Key('victory-action')));
      await tester.pump();

      // Assert
      expect(find.byKey(const Key('no-slide-left')), findsOneWidget);
    });

    testWidgets('should_not_say_no_slide_is_left_when_keep_playing_fails', (
      tester,
    ) async {
      // Rule: MRG-08, MRG-14.
      // Arrange
      await _openWonScreen(tester, resumeFails: true);

      // Act
      await tester.tap(find.byKey(const Key('victory-action')));
      await tester.pump();

      // Assert: only the failure is told.
      expect(find.byKey(const Key('no-slide-left')), findsNothing);
      expect(find.textContaining('The match could not go on'), findsOneWidget);
    });

    testWidgets('should_start_a_new_game_when_new_game_is_pressed_on_a_win', (
      tester,
    ) async {
      // Rule: MRG-08, MRG-14.
      // Arrange
      final controls = await _openWonScreen(tester);
      // The test's screen is short: the pop-up scrolls to its buttons.
      await tester.ensureVisible(find.byKey(const Key('victory-new-game')));

      // Act
      await tester.tap(find.byKey(const Key('victory-new-game')));
      await tester.pump();

      // Assert
      expect(controls.asked, ['restart']);
    });

    testWidgets('should_start_a_new_game_when_new_game_is_pressed_in_play', (
      tester,
    ) async {
      // Rule: MRG-13.
      // Arrange
      late _FakeRecordingControls controls;
      final match =
          InMemoryActiveMatch<
            UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
          >();
      await tester.pumpWidget(
        MaterialApp(
          home: MergeScreen(
            look: _still,
            showBest: _noBest,
            startMatch: (view) async => controls = _FakeRecordingControls(
              await _start(_FakeCountingView(view), match),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(GameEntrance.length);

      // Act
      await tester.tap(find.byKey(const Key('new-game')));
      await tester.pump();

      // Assert
      expect(controls.asked, ['restart']);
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

    testWidgets('should_say_why_when_the_match_cannot_pause_on_hiding', (
      tester,
    ) async {
      // Rule: MRG-13.
      // Arrange
      final match =
          InMemoryActiveMatch<
            UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
          >();
      await tester.pumpWidget(
        MaterialApp(
          home: MergeScreen(
            look: _still,
            showBest: _noBest,
            startMatch: (view) async =>
                _FakeFailingControls(await _start(view, match)),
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

    testWidgets('should_say_why_when_a_new_game_cannot_start', (tester) async {
      // Rule: MRG-14.
      // Arrange: a lost match on its defeat pop-up, whose restart fails.
      late IUndoControls<MergeInput> controls;
      final counter = await _openFailingScreen(
        tester,
        (inner) => controls = _FakeFailingMoveControls(inner),
      );
      for (
        var played = 0;
        counter.last.phase == PhaseView.playing && played < _moveLimit;
        played++
      ) {
        await controls.play(MergeInput(played % 6));
      }
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byKey(const Key('retry')));
      await tester.pumpAndSettle();

      // Assert: the player is told, and can try again from the pop-up.
      expect(find.textContaining('disk full'), findsOneWidget);
      expect(find.byKey(const Key('retry')), findsOneWidget);
    });

    testWidgets('should_say_why_when_a_slide_cannot_be_played', (tester) async {
      // Rule: MRG-03.
      // Arrange
      await _openFailingScreen(
        tester,
        (inner) => _FakeFailingMoveControls(inner, playFails: true),
      );

      // Act
      await tester.drag(find.byKey(const Key('board')), const Offset(-200, 0));
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('disk full'), findsOneWidget);
    });

    testWidgets('should_say_why_when_a_slide_cannot_be_taken_back', (
      tester,
    ) async {
      // Rule: MRG-10.
      // Arrange
      await _openFailingScreen(tester, _FakeFailingMoveControls.new);

      // Act
      await tester.tap(find.byKey(const Key('undo')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('disk full'), findsOneWidget);
    });

    testWidgets('should_say_why_when_a_slide_cannot_be_played_again', (
      tester,
    ) async {
      // Rule: MRG-10.
      // Arrange
      await _openFailingScreen(tester, _FakeFailingMoveControls.new);

      // Act
      await tester.tap(find.byKey(const Key('redo')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('disk full'), findsOneWidget);
    });

    testWidgets('should_say_why_when_the_match_cannot_resume', (tester) async {
      // Rule: MRG-13.
      // Arrange
      await _openFailingScreen(tester, _FakeFailingMoveControls.new);
      await tester.tap(find.byKey(const Key('pause')));
      await tester.pump();
      await tester.pump();

      // Act
      await tester.tap(find.byKey(const Key('resume')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('disk full'), findsOneWidget);
    });
  });
}

/// The board's tile numbers, sorted, so two boards can be compared.
List<String> _numbersShown(WidgetTester tester) => _tileNumbers(tester)..sort();

/// Shows no best score: these tests are about the match.
Future<void> _noBest(IHighScoreView view) async {}
