import 'package:adapters/presenters/music_track.dart';
import 'package:application/use_cases/session_observers.dart';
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
import 'package:test/test.dart';

/// A clock that never moves.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// Keeps every Merge view model the controls show.
final class _FakeMergeView implements IMatchView<MergeViewModel> {
  final List<IBoardMotion> played = [];

  @override
  Future<void> play(IBoardMotion motion) async => played.add(motion);

  final List<MergeViewModel> shown = [];

  @override
  void show(MergeViewModel viewModel) => shown.add(viewModel);

  @override
  bool get isOpen => true;
}

const _geometry = HexGeometry();

void main() {
  group('UndoControls', () {
    test('should_take_the_slide_back_when_undone', () async {
      // Rule: MRG-10.
      // Arrange
      final view = _FakeMergeView();
      final controls = await _start(view);
      final before = view.shown.last.tiles;
      await _playFirstLegalSlide(controls);

      // Act
      final accepted = await controls.undo();

      // Assert
      expect([accepted, view.shown.last.tiles], [true, before]);
    });

    test('should_deal_a_new_match_when_restarted', () async {
      // Rule: MRG-14.
      // Arrange
      final view = _FakeMergeView();
      final controls = await _start(view);
      final dealt = view.shown.first.tiles;
      await _playFirstLegalSlide(controls);

      // Act
      await controls.restart();

      // Assert: the restart deals from the same seed, so the new match
      // starts as the first one did.
      expect(view.shown.last.tiles, dealt);
    });

    test('should_play_the_slide_again_when_redone', () async {
      // Rule: MRG-10.
      // Arrange
      final view = _FakeMergeView();
      final controls = await _start(view);
      await _playFirstLegalSlide(controls);
      final after = view.shown.last.tiles;
      await controls.undo();

      // Act
      final accepted = await controls.redo();

      // Assert
      expect([accepted, view.shown.last.tiles], [true, after]);
    });

    test('should_show_nothing_new_when_there_is_nothing_to_undo', () async {
      // Rule: MRG-10.
      // Arrange
      final view = _FakeMergeView();
      final controls = await _start(view);

      // Act
      final accepted = await controls.undo();

      // Assert
      expect([accepted, view.shown.length], [false, 1]);
    });
  });
}

/// Starts a Merge match as `main` wires it, behind its undo controls.
Future<IUndoControls<MergeInput>> _start(
  IMatchView<MergeViewModel> view,
) async {
  final match =
      InMemoryActiveMatch<
        UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
      >();
  final presenter = await MatchPresenter.start(
    open: () => StartGameUseCase(
      const MergeFactory(_geometry),
      _FakeClock(),
      match,
      SessionObservers(
        turns: const <IObserver<IMergeEvent>>[],
        match: const [],
        failures: const [],
      ),
    ).execute(const StartGameRequest(seed: 3)),
    restart: () => StartGameUseCase(
      const MergeFactory(_geometry),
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
  );
  return UndoControls(
    presenter,
    UndoMoveUseCase(match),
    RedoMoveUseCase(match),
  );
}

/// Plays the first slide the board accepts, trying the directions in order.
Future<void> _playFirstLegalSlide(IUndoControls<MergeInput> controls) async {
  for (var index = 0; index < _geometry.directions.length; index++) {
    if (await controls.play(MergeInput(index))) return;
  }
  fail('no slide was accepted');
}
