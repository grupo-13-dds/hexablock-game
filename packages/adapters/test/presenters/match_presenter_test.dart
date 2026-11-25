import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/lines/lines_view_model.dart';
import 'package:adapters/presenters/lines/lines_view_model_mapper.dart';
import 'package:adapters/mappers/i_view_model_mapper.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/presenters/merge/merge_view_model.dart';
import 'package:adapters/presenters/merge/merge_view_model_mapper.dart';
import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:adapters/repositories/in_memory_progress_repository.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/load_progress_use_case.dart';
import 'package:application/use_cases/match_snapshot.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/progress_saving_use_case.dart';
import 'package:application/use_cases/read_match_use_case.dart';
import 'package:application/use_cases/redo_move_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:application/use_cases/undo_move_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

/// A clock that never moves.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// Keeps every view model the presenter shows.
final class _FakeView implements IMatchView<LinesViewModel> {
  final List<LinesViewModel> shown = [];

  @override
  void show(LinesViewModel viewModel) => shown.add(viewModel);
}

/// More moves than any match needs, so a broken match fails the test.
const int _moveLimit = 2000;

/// Keeps every Merge view model the presenter shows.
final class _FakeMergeView implements IMatchView<MergeViewModel> {
  final List<MergeViewModel> shown = [];

  @override
  void show(MergeViewModel viewModel) => shown.add(viewModel);
}

/// Shows the presenter's snapshot itself, so a test reads exactly what a
/// mapper is given.
final class _FakeSnapshotMapper
    implements IViewModelMapper<LinesState, MatchSnapshot<LinesState>> {
  @override
  MatchSnapshot<LinesState> toViewModel(MatchSnapshot<LinesState> match) =>
      match;
}

/// Keeps every snapshot the presenter shows.
final class _FakeSnapshotView implements IMatchView<MatchSnapshot<LinesState>> {
  final List<MatchSnapshot<LinesState>> shown = [];

  @override
  void show(MatchSnapshot<LinesState> viewModel) => shown.add(viewModel);
}

const _factory = LinesFactory(HexGeometry());

const _mergeGeometry = HexGeometry();
const _mergeFactory = MergeFactory(_mergeGeometry);

void main() {
  group('MatchPresenter', () {
    test('should_show_the_board_when_the_match_starts', () async {
      // Arrange
      final view = _FakeView();

      // Act
      await _start(view, InMemoryProgressRepository());

      // Assert
      expect(
        [view.shown.length, view.shown.single.phase, view.shown.single.score],
        [1, MatchPhase.playing, 0],
      );
    });

    test('should_show_the_new_board_when_a_move_is_accepted', () async {
      // Arrange
      final view = _FakeView();
      final presenter = await _start(view, InMemoryProgressRepository());

      // Act
      await _playFirstLegalMove(presenter, view.shown.last);

      // Assert
      expect(view.shown.last.fills, isNotEmpty);
    });

    test('should_show_nothing_new_when_a_move_is_rejected', () async {
      // Arrange
      final view = _FakeView();
      final presenter = await _start(view, InMemoryProgressRepository());

      // Act
      final result = await presenter.play(
        PlacePiece(0, const HexCoord(99, 99)),
      );

      // Assert
      expect([result.accepted, view.shown.length], [false, 1]);
    });

    test('should_show_a_paused_match_when_paused', () async {
      // Arrange
      final view = _FakeView();
      final presenter = await _start(view, InMemoryProgressRepository());

      // Act
      await presenter.pause();

      // Assert
      expect(view.shown.last.phase, MatchPhase.paused);
    });

    test('should_show_a_playing_match_when_resumed', () async {
      // Arrange
      final view = _FakeView();
      final presenter = await _start(view, InMemoryProgressRepository());
      await presenter.pause();

      // Act
      await presenter.resume();

      // Assert
      expect(view.shown.last.phase, MatchPhase.playing);
    });

    test('should_save_the_high_score_when_the_match_ends', () async {
      // Rule: LIN-12, APP-09.
      // Arrange
      final view = _FakeView();
      final repository = InMemoryProgressRepository();
      final presenter = await _start(view, repository);
      for (
        var played = 0;
        view.shown.last.phase == MatchPhase.playing && played < _moveLimit;
        played++
      ) {
        if (!await _playFirstLegalMove(presenter, view.shown.last)) break;
      }

      // Act
      final saved = await LoadProgressUseCase(
        repository,
      ).execute(_factory.gameId);

      // Assert
      expect(
        [view.shown.last.phase, saved.scoreFor(LevelId.none)],
        [MatchPhase.gameOver, view.shown.last.score],
      );
    });
  });
  group('MatchPresenter snapshots', () {
    test('should_count_the_move_when_a_move_is_accepted', () async {
      // Rule: LIN-04.
      // Arrange
      final view = _FakeSnapshotView();
      final presenter = await _startSnapshots(view);
      final piece = view.shown.last.state.tray.pieces.first;
      final anchor = view.shown.last.state.board.outline.cells.firstWhere(
        (cell) =>
            piece.cellsAt(cell).every(view.shown.last.state.board.isEmpty),
      );

      // Act
      await presenter.play(PlacePiece(0, anchor));

      // Assert
      expect([view.shown.first.moves, view.shown.last.moves], [0, 1]);
    });

    test(
      'should_give_the_playing_time_without_showing_the_match_again',
      () async {
        // Rule: FIT-11.
        // Arrange
        final view = _FakeSnapshotView();
        final presenter = await _startSnapshots(view);

        // Act
        final elapsed = await presenter.elapsed();

        // Assert: the time is read, and nothing is drawn again for it.
        expect([elapsed, view.shown.length], [Duration.zero, 1]);
      },
    );
  });

  group('MatchPresenter on a match with undo', () {
    test('should_take_the_slide_back_when_undo_is_applied', () async {
      // Rule: MRG-10.
      // Arrange
      final view = _FakeMergeView();
      final match = _mergeMatch();
      final presenter = await _startMerge(view, match);
      final before = view.shown.last.tiles;
      await _playFirstLegalSlide(presenter);

      // Act
      final result = await presenter.apply(UndoMoveUseCase(match));

      // Assert
      expect([result.accepted, view.shown.last.tiles], [true, before]);
    });

    test('should_play_the_slide_again_when_redo_is_applied', () async {
      // Rule: MRG-10.
      // Arrange
      final view = _FakeMergeView();
      final match = _mergeMatch();
      final presenter = await _startMerge(view, match);
      await _playFirstLegalSlide(presenter);
      final after = view.shown.last.tiles;
      await presenter.apply(UndoMoveUseCase(match));

      // Act
      final result = await presenter.apply(RedoMoveUseCase(match));

      // Assert
      expect([result.accepted, view.shown.last.tiles], [true, after]);
    });

    test('should_show_nothing_new_when_the_match_refuses_the_action', () async {
      // Rule: MRG-10.
      // Arrange
      final view = _FakeMergeView();
      final match = _mergeMatch();
      final presenter = await _startMerge(view, match);

      // Act: nothing was played, so there is nothing to undo.
      final result = await presenter.apply(UndoMoveUseCase(match));

      // Assert
      expect([result.accepted, view.shown.length], [false, 1]);
    });
  });
}

/// A new slot for a Lines match.
InMemoryActiveMatch<GameSession<Color, PlacePiece, LinesState>> _linesMatch() =>
    InMemoryActiveMatch<GameSession<Color, PlacePiece, LinesState>>();

/// A new slot for a Merge match.
InMemoryActiveMatch<UndoableGameSession<MergeTile, SlideMove, MergeState>>
_mergeMatch() =>
    InMemoryActiveMatch<
      UndoableGameSession<MergeTile, SlideMove, MergeState>
    >();

Future<MatchPresenter<PlacePiece, LinesState, LinesViewModel>> _start(
  IMatchView<LinesViewModel> view,
  InMemoryProgressRepository repository,
) {
  final match = _linesMatch();
  return MatchPresenter.start(
    startGame: () => StartGameUseCase(
      _factory,
      _FakeClock(),
      match,
    ).execute(const StartGameRequest(seed: 3)),
    // Wired as `main` wires it: the move saves the progress when it ends the
    // match.
    play: ProgressSavingUseCase(
      ApplyMoveUseCase<Color, PlacePiece, LinesState>(match),
      SaveProgressUseCase(
        repository,
        _factory.gameId,
        _factory.createProgressModel(),
      ),
    ),
    pause: PauseGameUseCase(match),
    resume: ResumeGameUseCase(match),
    read: ReadMatchUseCase<Color, PlacePiece, LinesState>(match),
    mapper: const LinesViewModelMapper(HexBoardLayout()),
    view: view,
  );
}

/// Plays the first placement the shown board accepts; whether one was found.
Future<bool> _playFirstLegalMove(
  MatchPresenter<PlacePiece, LinesState, LinesViewModel> presenter,
  LinesViewModel shown,
) async {
  for (var slot = 0; slot < shown.tray.length; slot++) {
    if (shown.usedSlots.contains(slot)) continue;
    for (final cell in shown.cells) {
      final result = await presenter.play(PlacePiece(slot, cell.coord));
      if (result.accepted) return true;
    }
  }
  return false;
}

Future<MatchPresenter<SlideMove, MergeState, MergeViewModel>> _startMerge(
  IMatchView<MergeViewModel> view,
  InMemoryActiveMatch<UndoableGameSession<MergeTile, SlideMove, MergeState>>
  match,
) => MatchPresenter.start(
  startGame: () => StartGameUseCase(
    _mergeFactory,
    _FakeClock(),
    match,
  ).execute(const StartGameRequest(seed: 3)),
  play: ApplyMoveUseCase<MergeTile, SlideMove, MergeState>(match),
  pause: PauseGameUseCase(match),
  resume: ResumeGameUseCase(match),
  read: ReadMatchUseCase<MergeTile, SlideMove, MergeState>(match),
  mapper: MergeViewModelMapper(
    const HexBoardLayout(),
    _mergeGeometry.directions,
  ),
  view: view,
);

/// Plays the first slide the board accepts, trying the grid's directions in
/// order.
Future<void> _playFirstLegalSlide(
  MatchPresenter<SlideMove, MergeState, MergeViewModel> presenter,
) async {
  for (final direction in _mergeGeometry.directions) {
    if ((await presenter.play(SlideMove(direction))).accepted) return;
  }
  fail('no slide was accepted');
}

Future<MatchPresenter<PlacePiece, LinesState, MatchSnapshot<LinesState>>>
_startSnapshots(IMatchView<MatchSnapshot<LinesState>> view) {
  final match = _linesMatch();
  return MatchPresenter.start(
    startGame: () => StartGameUseCase(
      _factory,
      _FakeClock(),
      match,
    ).execute(const StartGameRequest(seed: 3)),
    play: ApplyMoveUseCase<Color, PlacePiece, LinesState>(match),
    pause: PauseGameUseCase(match),
    resume: ResumeGameUseCase(match),
    read: ReadMatchUseCase<Color, PlacePiece, LinesState>(match),
    mapper: _FakeSnapshotMapper(),
    view: view,
  );
}
