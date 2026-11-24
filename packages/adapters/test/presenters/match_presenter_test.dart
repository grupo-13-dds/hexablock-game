import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/lines/lines_view_model.dart';
import 'package:adapters/presenters/lines/lines_view_model_mapper.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/repositories/in_memory_progress_repository.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/load_progress_use_case.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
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

const _factory = LinesFactory(HexGeometry());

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
      // Rule: LIN-12.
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
}

Future<MatchPresenter<Color, PlacePiece, LinesState, LinesViewModel>> _start(
  IMatchView<LinesViewModel> view,
  InMemoryProgressRepository repository,
) => MatchPresenter.start(
  startGame: StartGameUseCase(_factory, _FakeClock()),
  seed: 3,
  applyMove: ApplyMoveUseCase<Color, PlacePiece, LinesState>(),
  pause: PauseGameUseCase(),
  resume: ResumeGameUseCase(),
  saveProgress: SaveProgressUseCase(
    repository,
    _factory.gameId,
    _factory.createProgressModel(),
  ),
  mapper: const LinesViewModelMapper(HexBoardLayout()),
  view: view,
);

/// Plays the first placement the shown board accepts; whether one was found.
Future<bool> _playFirstLegalMove(
  MatchPresenter<Color, PlacePiece, LinesState, LinesViewModel> presenter,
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
