import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:adapters/presenters/music_track.dart';
import 'package:adapters/presenters/sound_cue.dart';
import 'package:adapters/presenters/i_audio_facade.dart';
import 'dart:async';
import 'package:adapters/presenters/i_board_motion.dart';
import 'package:adapters/presenters/silent_audio.dart';
import 'package:adapters/presenters/merge/merge_choreographer.dart';
import 'package:adapters/presenters/lines/lines_choreographer.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/lines/lines_view_model.dart';
import 'package:adapters/presenters/lines/lines_input.dart';
import 'package:adapters/presenters/lines/lines_input_mapper.dart';
import 'package:adapters/presenters/lines/lines_view_model_mapper.dart';
import 'package:adapters/mappers/i_input_mapper.dart';
import 'package:adapters/mappers/i_view_model_mapper.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/presenters/match_sound_observer.dart';
import 'package:adapters/presenters/merge/merge_input.dart';
import 'package:adapters/presenters/merge/merge_input_mapper.dart';
import 'package:adapters/presenters/merge/merge_view_model.dart';
import 'package:adapters/presenters/merge/merge_view_model_mapper.dart';
import 'package:adapters/presenters/phase_view.dart';
import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:adapters/repositories/in_memory_pending_saves.dart';
import 'package:adapters/repositories/in_memory_progress_repository.dart';
import 'package:application/i_use_case.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:application/use_cases/load_progress_use_case.dart';
import 'package:application/use_cases/match_snapshot.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/decorators/save_progress_on_match_end_use_case.dart';
import 'package:application/use_cases/read_elapsed_time_use_case.dart';
import 'package:application/use_cases/read_match_use_case.dart';
import 'package:application/use_cases/redo_move_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/decorators/retry_progress_save_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:application/use_cases/undo_move_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/states/continuable_victory_state.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/lines/piece_color.dart';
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
  final List<IBoardMotion> played = [];

  @override
  Future<void> play(IBoardMotion motion) async => played.add(motion);

  final List<LinesViewModel> shown = [];

  @override
  void show(LinesViewModel viewModel) => shown.add(viewModel);

  @override
  bool get isOpen => true;
}

/// More moves than any match needs, so a broken match fails the test.
const int _moveLimit = 2000;

/// Keeps every Merge view model the presenter shows.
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

/// Shows the presenter's snapshot itself, so a test reads exactly what a
/// mapper is given.
final class _FakeSnapshotMapper
    implements IViewModelMapper<LinesState, MatchSnapshot<LinesState>> {
  @override
  MatchSnapshot<LinesState> toViewModel(MatchSnapshot<LinesState> match) =>
      match;
}

/// Plays each input as the move it already is, so a presenter test plays
/// any move it names, an illegal one included.
final class _FakeMoveAsInput<TState, TMove>
    implements IInputMapper<TState, TMove, TMove> {
  @override
  TMove toMove(TMove input, TState state) => input;
}

/// Reads the match through the real query and counts how often it was
/// asked to.
final class _FakeCountingRead
    implements IUseCase<CurrentMatchRequest, MatchSnapshot<LinesState>> {
  _FakeCountingRead(this._inner);

  final IUseCase<CurrentMatchRequest, MatchSnapshot<LinesState>> _inner;

  /// How many times the match was read.
  int calls = 0;

  @override
  Future<MatchSnapshot<LinesState>> execute(CurrentMatchRequest input) {
    calls++;
    return _inner.execute(input);
  }
}

/// Keeps every snapshot the presenter shows.
final class _FakeSnapshotView implements IMatchView<MatchSnapshot<LinesState>> {
  final List<IBoardMotion> played = [];

  @override
  Future<void> play(IBoardMotion motion) async => played.add(motion);

  final List<MatchSnapshot<LinesState>> shown = [];

  @override
  void show(MatchSnapshot<LinesState> viewModel) => shown.add(viewModel);

  @override
  bool get isOpen => true;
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
        [1, PhaseView.playing, 0],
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
      final view = _FakeSnapshotView();
      final presenter = await _startSnapshots(view);

      // Act
      final accepted = await presenter.play(
        PlacePiece(0, const HexCoord(99, 99)),
      );

      // Assert
      expect([accepted, view.shown.length], [false, 1]);
    });

    test('should_show_a_paused_match_when_paused', () async {
      // Arrange
      final view = _FakeView();
      final presenter = await _start(view, InMemoryProgressRepository());

      // Act
      await presenter.pause();

      // Assert
      expect(view.shown.last.phase, PhaseView.paused);
    });

    test('should_show_a_playing_match_when_resumed', () async {
      // Arrange
      final view = _FakeView();
      final presenter = await _start(view, InMemoryProgressRepository());
      await presenter.pause();

      // Act
      await presenter.resume();

      // Assert
      expect(view.shown.last.phase, PhaseView.playing);
    });

    test('should_save_the_high_score_when_the_match_ends', () async {
      // Rule: LIN-12, APP-09.
      // Arrange
      final view = _FakeView();
      final repository = InMemoryProgressRepository();
      final presenter = await _start(view, repository);
      for (
        var played = 0;
        view.shown.last.phase == PhaseView.playing && played < _moveLimit;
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
        [PhaseView.lost, view.shown.last.score],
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
      'should_give_the_playing_time_without_showing_the_match_again_when_the_time_is_read',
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

    test('should_open_the_match_with_the_open_action_when_started', () async {
      // Rule: LIN-13.
      // Arrange
      final match = _linesMatch();
      final runs = <String>[];

      // Act
      await _presenterOver(match, runs, _FakeSnapshotView());

      // Assert
      expect(runs, ['open']);
    });

    test('should_deal_and_show_a_new_match_when_restarted', () async {
      // Rule: LIN-14.
      // Arrange
      final match = _linesMatch();
      final runs = <String>[];
      final view = _FakeSnapshotView();
      final presenter = await _presenterOver(match, runs, view);
      final first = match.current;

      // Act
      await presenter.restart();

      // Assert
      expect(runs, ['open', 'restart']);
      expect(match.current, isNot(same(first)));
      expect(view.shown, hasLength(2));
    });

    test(
      'should_fail_with_the_reason_when_the_match_refuses_the_restart',
      () async {
        // Arrange
        final match = _linesMatch();
        final view = _FakeSnapshotView();
        final presenter = await _presenterOver(
          match,
          [],
          view,
          restart: () async => const ActionResult.rejected('not now'),
        );

        // Act
        final restarting = presenter.restart();

        // Assert
        await expectLater(restarting, throwsStateError);
        expect(view.shown, hasLength(1));
      },
    );

    test('should_not_read_the_whole_match_when_the_time_is_read', () async {
      // Rule: FIT-11.
      // Arrange: the whole-match read counts its calls.
      final match = _linesMatch();
      final read = _FakeCountingRead(
        ReadMatchUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
          match,
        ),
      );
      final presenter = await MatchPresenter.start(
        open: () => StartGameUseCase(
          _factory,
          _FakeClock(),
          match,
          SessionObservers(
            turns: const <IObserver<ILinesEvent>>[],
            match: const [],
            failures: const [],
          ),
        ).execute(const StartGameRequest(seed: 3)),
        restart: () => StartGameUseCase(
          _factory,
          _FakeClock(),
          match,
          SessionObservers(
            turns: const <IObserver<ILinesEvent>>[],
            match: const [],
            failures: const [],
          ),
        ).execute(const StartGameRequest(seed: 3)),
        play: ApplyMoveUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
          match,
        ),
        pause: PauseGameUseCase(match),
        resume: ResumeGameUseCase(match),
        read: read,
        elapsed: ReadElapsedTimeUseCase(match),
        inputMapper: _FakeMoveAsInput<LinesState, PlacePiece>(),
        mapper: _FakeSnapshotMapper(),
        view: _FakeSnapshotView(),
        beats: LinesChoreographer(),
        audio: const SilentAudio(),
        music: const MusicTrack('test'),
      );
      final readsBefore = read.calls;

      // Act
      await presenter.elapsed();

      // Assert: no snapshot, so no copy of the state, for a clock tick.
      expect(read.calls, readsBefore);
    });

    test(
      'should_fail_with_the_reason_when_the_match_refuses_the_start',
      () async {
        // Arrange: a start the match refuses.
        final match = _linesMatch();
        final view = _FakeSnapshotView();

        // Act
        final starting = MatchPresenter.start(
          open: () async => const ActionResult.rejected('no level'),
          restart: () async => const ActionResult.rejected('no level'),
          play:
              ApplyMoveUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
                match,
              ),
          pause: PauseGameUseCase(match),
          resume: ResumeGameUseCase(match),
          read:
              ReadMatchUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
                match,
              ),
          elapsed: ReadElapsedTimeUseCase(match),
          inputMapper: _FakeMoveAsInput<LinesState, PlacePiece>(),
          mapper: _FakeSnapshotMapper(),
          view: view,
          beats: LinesChoreographer(),
          audio: const SilentAudio(),
          music: const MusicTrack('test'),
        );

        // Assert: a clear error with the reason, and nothing shown.
        await expectLater(
          starting,
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              contains('no level'),
            ),
          ),
        );
        expect(view.shown, isEmpty);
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

    test(
      'should_show_a_playing_match_when_the_player_keeps_playing_a_win',
      () async {
        // Rule: MRG-08.
        // Arrange: the slot holds a Merge match just won.
        final view = _FakeMergeView();
        final match = _mergeMatch();
        final presenter = await _startMerge(view, match);
        match.replace(_wonMerge());

        // Act
        await presenter.resume();

        // Assert
        expect(view.shown.last.phase, PhaseView.playing);
      },
    );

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
  group('MatchPresenter beats', () {
    test(
      'should_play_each_beat_and_its_sound_first_when_a_move_is_accepted',
      () async {
        // Rule: PAT-10.
        // Arrange
        final view = _FakeGatedView();
        final audio = _FakeAudio();
        final presenter = await _startWithBeats(view, audio);
        view.log.clear();
        audio.log.clear();

        // Act
        final played = await presenter.play(_center);

        // Assert: the placed piece appears with its sound, then the match.
        expect(played, isTrue);
        expect(view.log, ['play', 'show']);
        expect(audio.log, ['place', 'beatsOver']);
      },
    );

    test(
      'should_ignore_a_move_when_the_last_one_is_still_being_shown',
      () async {
        // Rule: PAT-10.
        // Arrange
        final view = _FakeGatedView();
        final presenter = await _startWithBeats(view, _FakeAudio());
        view.gate = Completer<void>();
        final first = presenter.play(_center);
        await pumpEventQueue();

        // Act
        final second = await presenter.play(
          const PlacePiece(1, HexCoord(2, 0)),
        );

        // Assert
        expect(second, isFalse);
        view.gate.complete();
        expect(await first, isTrue);
      },
    );

    test('should_still_say_the_beats_are_over_when_a_motion_fails', () async {
      // Rule: PAT-10.
      // Arrange
      final view = _FakeGatedView();
      final audio = _FakeAudio();
      final presenter = await _startWithBeats(view, audio);
      audio.log.clear();
      view.gate = Completer<void>();
      final played = presenter.play(_center);
      await pumpEventQueue();

      // Act: the screen closes in the middle of the move's motion.
      view.gate.completeError(StateError('the screen was closed'));

      // Assert: a held jingle is played now, not after a later move.
      await expectLater(played, throwsStateError);
      expect(audio.log.last, 'beatsOver');
    });

    test(
      'should_lower_the_music_before_playing_it_when_the_match_opens_paused',
      () async {
        // Rule: APP-10.
        // Arrange
        final audio = _FakeAudio();

        // Act
        await _startWithBeats(_FakeGatedView(), audio, pausedAtOpen: true);

        // Assert: the track never starts at full volume.
        expect(audio.log.where((entry) => entry.endsWith(' music')), [
          'lower music',
          'play music',
        ]);
      },
    );

    test('should_play_no_music_when_the_screen_closed_while_opening', () async {
      // Rule: APP-10.
      // Arrange: the player went back before the match was read.
      final audio = _FakeAudio();
      final view = _FakeGatedView()..isOpen = false;

      // Act
      await _startWithBeats(view, audio);

      // Assert: the screen below keeps its own music.
      expect(audio.log, isNot(contains('play music')));
    });

    test(
      'should_raise_the_music_before_playing_it_when_the_match_opens_playing',
      () async {
        // Rule: APP-10.
        // Arrange
        final audio = _FakeAudio();

        // Act
        await _startWithBeats(_FakeGatedView(), audio);

        // Assert
        expect(audio.log.where((entry) => entry.endsWith(' music')), [
          'raise music',
          'play music',
        ]);
      },
    );

    test('should_pause_and_show_it_when_asked_while_a_move_is_shown', () async {
      // Rule: PAT-10.
      // Arrange
      final view = _FakeGatedView();
      final presenter = await _startWithBeats(view, _FakeAudio());
      view.gate = Completer<void>();
      final move = presenter.play(_center);
      await pumpEventQueue();

      // Act
      final pausing = presenter.pause();
      view.gate.complete();
      await move;
      await pausing;

      // Assert: the move's own show reads the match again, so it stays
      // paused.
      expect(view.shown.last.phase, MatchPhase.paused);
    });

    test(
      'should_play_no_refusal_sound_when_a_match_not_being_played_is_paused',
      () async {
        // Rule: APP-10.
        // Arrange: as when the app is left right after a win, the match is
        // not being played.
        final audio = _FakeAudio();
        final presenter = await _startWithBeats(
          _FakeGatedView(),
          audio,
          pausedAtOpen: true,
          matchSounds: true,
        );

        // Act
        await presenter.pause();

        // Assert
        expect(audio.log, isNot(contains(SoundCue.rejected.name)));
      },
    );

    test('should_pause_the_new_match_when_paused_during_a_restart', () async {
      // Rule: LIN-13.
      // Arrange: from the pause overlay, the player asks for a new game and
      // leaves while it is being dealt.
      final view = _FakeGatedView();
      final dealing = Completer<void>();
      final presenter = await _startWithBeats(
        view,
        _FakeAudio(),
        pausedAtOpen: true,
        beforeDeal: () => dealing.future,
      );
      final restart = presenter.restart();
      await pumpEventQueue();

      // Act
      final pausing = presenter.pause();
      dealing.complete();
      await restart;
      await pausing;

      // Assert
      expect(view.shown.last.phase, MatchPhase.paused);
    });

    test('should_still_pause_the_match_when_a_restart_fails', () async {
      // Rule: LIN-13.
      // Arrange: the player leaves while a new game is being dealt, and the
      // deal fails.
      final view = _FakeGatedView();
      final dealing = Completer<void>();
      final presenter = await _startWithBeats(
        view,
        _FakeAudio(),
        beforeDeal: () async {
          await dealing.future;
          throw StateError('storage full');
        },
      );
      final restart = presenter.restart();
      await pumpEventQueue();

      // Act
      final pausing = presenter.pause();
      dealing.complete();
      await expectLater(restart, throwsStateError);
      await pausing;

      // Assert
      expect(view.shown.last.phase, MatchPhase.paused);
    });

    test(
      'should_play_no_refusal_sound_when_resumed_during_a_restart',
      () async {
        // Rule: APP-10.
        // Arrange: Resume is pressed on the left match once the new one is
        // dealt but not shown yet.
        final audio = _FakeAudio();
        final dealing = Completer<void>();
        final presenter = await _startWithBeats(
          _FakeGatedView(),
          audio,
          pausedAtOpen: true,
          matchSounds: true,
          afterDeal: () => dealing.future,
        );
        final restart = presenter.restart();
        await pumpEventQueue();

        // Act
        final resuming = presenter.resume();
        dealing.complete();
        await restart;
        await resuming;

        // Assert
        expect(audio.log, isNot(contains(SoundCue.rejected.name)));
      },
    );

    test(
      'should_show_nothing_before_the_move_ends_when_paused_while_it_is_shown',
      () async {
        // Rule: PAT-10.
        // Arrange
        final view = _FakeGatedView();
        final presenter = await _startWithBeats(view, _FakeAudio());
        view.gate = Completer<void>();
        final move = presenter.play(_center);
        await pumpEventQueue();
        final shownBefore = view.shown.length;

        // Act
        final pausing = presenter.pause();
        await pumpEventQueue();

        // Assert: the board is not drawn over the move's motion.
        expect(view.shown.length, shownBefore);
        view.gate.complete();
        await move;
        await pausing;
      },
    );
  });
}

/// A new slot for a Lines match.
InMemoryActiveMatch<
  GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
>
_linesMatch() =>
    InMemoryActiveMatch<
      GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
    >();

/// A new slot for a Merge match.
InMemoryActiveMatch<
  UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
>
_mergeMatch() =>
    InMemoryActiveMatch<
      UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
    >();

/// A Merge match won, in the victory the player may keep playing from.
UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent> _wonMerge() {
  final counter = MoveCounter();
  final timer = MatchTimer(_FakeClock());
  return _mergeFactory.createSession(
    GameEngine<MergeTile, SlideMove, MergeState, IMergeEvent>(
      _mergeFactory.createRules(
        _mergeFactory.createScoringPolicy(counter, timer),
        counter,
        timer,
      ),
      _mergeFactory.createInitialState(
        _mergeFactory.createBoardBuilder().build(),
        _mergeFactory.createPieceSource(),
        3,
      ),
    ),
    const ContinuableVictoryState(),
    moveCounter: counter,
    timer: timer,
  );
}

Future<MatchPresenter<LinesInput, PlacePiece, LinesState, LinesViewModel>>
_start(IMatchView<LinesViewModel> view, InMemoryProgressRepository repository) {
  final match = _linesMatch();
  return MatchPresenter.start(
    open: () => StartGameUseCase(
      _factory,
      _FakeClock(),
      match,
      SessionObservers(
        turns: const <IObserver<ILinesEvent>>[],
        match: const [],
        failures: const [],
      ),
    ).execute(const StartGameRequest(seed: 3)),
    restart: () => StartGameUseCase(
      _factory,
      _FakeClock(),
      match,
      SessionObservers(
        turns: const <IObserver<ILinesEvent>>[],
        match: const [],
        failures: const [],
      ),
    ).execute(const StartGameRequest(seed: 3)),
    // Wired as `main` wires it: the move saves the progress when it ends the
    // match.
    play: SaveProgressOnMatchEndUseCase(
      ApplyMoveUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(match),
      RetryProgressSaveUseCase(
        SaveProgressUseCase(
          repository,
          _factory.gameId,
          _factory.createProgressModel(),
        ),
        InMemoryPendingSaves(),
      ),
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
    beats: LinesChoreographer(),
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

Future<MatchPresenter<MergeInput, SlideMove, MergeState, MergeViewModel>>
_startMerge(
  IMatchView<MergeViewModel> view,
  InMemoryActiveMatch<
    UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
  >
  match,
) => MatchPresenter.start(
  open: () => StartGameUseCase(
    _mergeFactory,
    _FakeClock(),
    match,
    SessionObservers(
      turns: const <IObserver<IMergeEvent>>[],
      match: const [],
      failures: const [],
    ),
  ).execute(const StartGameRequest(seed: 3)),
  restart: () => StartGameUseCase(
    _mergeFactory,
    _FakeClock(),
    match,
    SessionObservers(
      turns: const <IObserver<IMergeEvent>>[],
      match: const [],
      failures: const [],
    ),
  ).execute(const StartGameRequest(seed: 3)),
  play: ApplyMoveUseCase<MergeTile, SlideMove, MergeState, IMergeEvent>(match),
  pause: PauseGameUseCase(match),
  resume: ResumeGameUseCase(match),
  read: ReadMatchUseCase<MergeTile, SlideMove, MergeState, IMergeEvent>(match),
  elapsed: ReadElapsedTimeUseCase(match),
  inputMapper: MergeInputMapper(_mergeGeometry.directions),
  mapper: MergeViewModelMapper(
    const HexBoardLayout(),
    _mergeGeometry.directions,
  ),
  view: view,
  beats: MergeChoreographer(),
  audio: const SilentAudio(),
  music: const MusicTrack('test'),
);

/// Plays the first slide the board accepts, trying the grid's directions in
/// order.
Future<void> _playFirstLegalSlide(
  MatchPresenter<MergeInput, SlideMove, MergeState, MergeViewModel> presenter,
) async {
  for (var index = 0; index < _mergeGeometry.directions.length; index++) {
    if (await presenter.play(MergeInput(index))) return;
  }
  fail('no slide was accepted');
}

Future<
  MatchPresenter<PlacePiece, PlacePiece, LinesState, MatchSnapshot<LinesState>>
>
_startSnapshots(IMatchView<MatchSnapshot<LinesState>> view) {
  final match = _linesMatch();
  return MatchPresenter.start(
    open: () => StartGameUseCase(
      _factory,
      _FakeClock(),
      match,
      SessionObservers(
        turns: const <IObserver<ILinesEvent>>[],
        match: const [],
        failures: const [],
      ),
    ).execute(const StartGameRequest(seed: 3)),
    restart: () => StartGameUseCase(
      _factory,
      _FakeClock(),
      match,
      SessionObservers(
        turns: const <IObserver<ILinesEvent>>[],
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
    inputMapper: _FakeMoveAsInput<LinesState, PlacePiece>(),
    mapper: _FakeSnapshotMapper(),
    view: view,
    beats: LinesChoreographer(),
    audio: const SilentAudio(),
    music: const MusicTrack('test'),
  );
}

/// A snapshot presenter over [match] whose open and restart each deal a
/// Lines match and record their name in [runs]; [restart] replaces the
/// restart.
Future<
  MatchPresenter<PlacePiece, PlacePiece, LinesState, MatchSnapshot<LinesState>>
>
_presenterOver(
  InMemoryActiveMatch<
    GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
  >
  match,
  List<String> runs,
  _FakeSnapshotView view, {
  Future<ActionResult> Function()? restart,
}) {
  final start = StartGameUseCase(
    _factory,
    _FakeClock(),
    match,
    SessionObservers(
      turns: const <IObserver<ILinesEvent>>[],
      match: const [],
      failures: const [],
    ),
  );
  return MatchPresenter.start(
    open: () {
      runs.add('open');
      return start.execute(const StartGameRequest(seed: 3));
    },
    restart:
        restart ??
        () {
          runs.add('restart');
          return start.execute(const StartGameRequest(seed: 4));
        },
    play: ApplyMoveUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
      match,
    ),
    pause: PauseGameUseCase(match),
    resume: ResumeGameUseCase(match),
    read: ReadMatchUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
      match,
    ),
    elapsed: ReadElapsedTimeUseCase(match),
    inputMapper: _FakeMoveAsInput<LinesState, PlacePiece>(),
    mapper: _FakeSnapshotMapper(),
    view: view,
    beats: LinesChoreographer(),
    audio: const SilentAudio(),
    music: const MusicTrack('test'),
  );
}

Future<void> _atOnce() async {}

/// A legal first move on any opening tray: slot 0 at the center.
const _center = PlacePiece(0, HexCoord.origin);

/// Keeps what the presenter asks of it, in order: `play` for each motion
/// and `show` for each snapshot; a motion waits for [gate] when one is set.
final class _FakeGatedView implements IMatchView<MatchSnapshot<LinesState>> {
  final List<String> log = [];
  final List<MatchSnapshot<LinesState>> shown = [];
  Completer<void> gate = Completer<void>()..complete();

  @override
  bool isOpen = true;

  @override
  Future<void> play(IBoardMotion motion) {
    log.add('play');
    return gate.future;
  }

  @override
  void show(MatchSnapshot<LinesState> viewModel) {
    log.add('show');
    shown.add(viewModel);
  }
}

/// Keeps the name of every cue played, and `beatsOver`.
final class _FakeAudio implements IAudioFacade {
  final List<String> log = [];

  @override
  void play(SoundCue cue) => log.add(cue.name);

  @override
  void afterBeats(SoundCue cue) => log.add('after ${cue.name}');

  @override
  void beatsOver() => log.add('beatsOver');

  @override
  void playMusic(MusicTrack track) => log.add('play music');

  @override
  void lowerMusic(MusicTrack track) => log.add('lower music');

  @override
  void raiseMusic(MusicTrack track) => log.add('raise music');

  @override
  void muteMusic() {}

  @override
  void unmuteMusic() {}

  @override
  void muteSounds() {}

  @override
  void unmuteSounds() {}
}

/// A snapshot presenter of a Lines match whose choreographer hears every
/// move, as `main` wires it, showing on [view] and sounding on [audio];
/// with [matchSounds], the match's own events sound on [audio] too.
Future<
  MatchPresenter<PlacePiece, PlacePiece, LinesState, MatchSnapshot<LinesState>>
>
_startWithBeats(
  _FakeGatedView view,
  IAudioFacade audio, {
  bool pausedAtOpen = false,
  bool matchSounds = false,
  Future<void> Function() beforeDeal = _atOnce,
  Future<void> Function() afterDeal = _atOnce,
}) {
  final match = _linesMatch();
  final choreographer = LinesChoreographer();
  final start = StartGameUseCase(
    _factory,
    _FakeClock(),
    match,
    SessionObservers(
      turns: [choreographer],
      match: [
        if (matchSounds) MatchSoundObserver(audio, const MusicTrack('test')),
      ],
      failures: const [],
    ),
  );
  return MatchPresenter.start(
    open: () async {
      final opened = await start.execute(const StartGameRequest(seed: 3));
      if (!pausedAtOpen) return opened;
      return PauseGameUseCase(match).execute(const CurrentMatchRequest());
    },
    restart: () async {
      await beforeDeal();
      final dealt = await start.execute(const StartGameRequest(seed: 3));
      await afterDeal();
      return dealt;
    },
    play: ApplyMoveUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
      match,
    ),
    pause: PauseGameUseCase(match),
    resume: ResumeGameUseCase(match),
    read: ReadMatchUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
      match,
    ),
    elapsed: ReadElapsedTimeUseCase(match),
    inputMapper: _FakeMoveAsInput<LinesState, PlacePiece>(),
    mapper: _FakeSnapshotMapper(),
    view: view,
    beats: choreographer,
    audio: audio,
    music: const MusicTrack('test'),
  );
}
