import 'package:application/i_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/progress.dart';
import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/listener_failed.dart';
import 'package:application/use_cases/load_progress_use_case.dart';
import 'package:adapters/presenters/audio_mixer.dart';
import 'package:adapters/presenters/music_track.dart';
import 'package:adapters/presenters/settings/language_view.dart';
import 'package:adapters/presenters/settings/settings_presenter.dart';
import 'package:adapters/repositories/json_file_settings_repository.dart';
import 'package:application/use_cases/current_settings_request.dart';
import 'package:application/use_cases/load_settings_use_case.dart';
import 'package:application/use_cases/save_settings_use_case.dart';
import 'package:adapters/presenters/high_score/high_score_presenter.dart';
import 'package:adapters/presenters/home/home_presenter.dart';
import 'package:domain/shared/optional.dart';
import 'package:adapters/presenters/home/high_score_card.dart';
import 'package:adapters/presenters/home/levels_card.dart';
import 'package:adapters/presenters/merge/merge_choreographer.dart';
import 'package:adapters/presenters/match_sound_observer.dart';
import 'package:adapters/presenters/lines/lines_choreographer.dart';
import 'package:adapters/presenters/fit/fit_choreographer.dart';
import 'package:adapters/logging/observer_failure_logger.dart';
import 'package:adapters/clock/stopwatch_clock.dart';
import 'package:adapters/logging/console_logger.dart';
import 'package:adapters/mappers/fit_level_json_mapper.dart';
import 'package:adapters/mappers/high_score_mark_mapper.dart';
import 'package:adapters/mappers/i_mark_mapper.dart';
import 'package:adapters/mappers/level_stars_mark_mapper.dart';
import 'package:adapters/mappers/lines_saved_match_json_mapper.dart';
import 'package:adapters/mappers/merge_saved_match_json_mapper.dart';
import 'package:adapters/presenters/account/account_presenter.dart';
import 'package:adapters/presenters/account/i_account_view.dart';
import 'package:adapters/presenters/fit/fit_input_mapper.dart';
import 'package:adapters/presenters/fit/fit_view_model_mapper.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/polygon.dart';
import 'package:adapters/presenters/cell_view.dart';
import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/leaderboard/high_score_result_label.dart';
import 'package:adapters/presenters/leaderboard/leaderboard_presenter.dart';
import 'package:adapters/presenters/leaderboard/level_stars_result_label.dart';
import 'package:adapters/presenters/leaderboard/ranked_game.dart';
import 'package:adapters/presenters/levels/level_grid_presenter.dart';
import 'package:adapters/presenters/lines/lines_input_mapper.dart';
import 'package:adapters/presenters/lines/lines_view_model_mapper.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/presenters/merge/merge_input_mapper.dart';
import 'package:adapters/presenters/merge/merge_view_model_mapper.dart';
import 'package:adapters/presenters/undo_controls.dart';
import 'package:adapters/remote/backend_api.dart';
import 'package:adapters/remote/http_auth_gateway.dart';
import 'package:adapters/remote/http_leaderboard_reader.dart';
import 'package:adapters/remote/http_level_gateway.dart';
import 'package:adapters/remote/http_progress_sync_gateway.dart';
import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:adapters/repositories/in_memory_pending_saves.dart';
import 'package:adapters/repositories/json_file_level_copy_repository.dart';
import 'package:adapters/repositories/json_file_player_name_store.dart';
import 'package:adapters/repositories/json_file_progress_repository.dart';
import 'package:adapters/repositories/json_file_token_store.dart';
import 'package:adapters/repositories/stored_user_context.dart';
import 'package:adapters/repositories/json_file_saved_match_repository.dart';
import 'package:adapters/repositories/json_level_catalog.dart';
import 'package:application/aspects/logged_use_case.dart';
import 'package:application/ports/i_pending_saves.dart';
import 'package:application/ports/leaderboard.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/leaderboard_request.dart';
import 'package:application/use_cases/list_levels_use_case.dart';
import 'package:application/use_cases/log_in_use_case.dart';
import 'package:application/use_cases/decorators/keep_match_after_action_use_case.dart';
import 'package:application/use_cases/keep_match_use_case.dart';
import 'package:application/use_cases/open_game_use_case.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/current_levels_request.dart';
import 'package:application/use_cases/current_progress_request.dart';
import 'package:application/use_cases/decorators/save_progress_on_match_end_use_case.dart';
import 'package:application/use_cases/decorators/sync_progress_after_save_use_case.dart';
import 'package:application/use_cases/read_elapsed_time_use_case.dart';
import 'package:application/use_cases/read_leaderboard_use_case.dart';
import 'package:application/use_cases/read_match_use_case.dart';
import 'package:application/use_cases/read_session_use_case.dart';
import 'package:application/use_cases/decorators/retry_progress_save_use_case.dart';
import 'package:application/use_cases/save_pending_progress_use_case.dart';
import 'package:application/use_cases/redo_move_use_case.dart';
import 'package:application/use_cases/refresh_levels_use_case.dart';
import 'package:application/use_cases/register_player_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/decorators/sync_progress_after_sign_in_use_case.dart';
import 'package:application/use_cases/sign_out_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:application/use_cases/start_level_use_case.dart';
import 'package:application/use_cases/sync_progress_use_case.dart';
import 'package:application/use_cases/undo_move_use_case.dart';
import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/saved_match_converter.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/shared/level_stars_progress.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_level_factory_source.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_scoring.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_rules.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'hexablock_app.dart';
import 'l10n/language_switch.dart';
import 'l10n/localized_texts.dart';
import 'screens/account_screen.dart';
import 'screens/fit_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/level_grid_screen.dart';
import 'screens/lines_screen.dart';
import 'screens/merge_screen.dart';
import 'screens/settings_screen.dart';
import 'theme/effects_switch.dart';
import 'theme/fit_palette.dart';
import 'theme/game_theme.dart';
import 'theme/lines_palette.dart';
import 'theme/merge_palette.dart';
import 'audio/audio_players_output.dart';
import 'audio/screen_music.dart';
import 'widgets/account_button.dart';
import 'widgets/cold_start_splash.dart';
import 'widgets/drag_gesture.dart';
import 'widgets/game_entry.dart';
import 'widgets/gesture_help.dart';
import 'widgets/gesture_help_switch.dart';
import 'widgets/leaderboard_button.dart';
import 'widgets/swipe_gesture.dart';

/// The composition root: it chooses which factory, repository, adapter and
/// aspect each use case gets. It picks each game's factory, grid and layout,
/// builds the adapters and one active-match slot per game, wraps every use
/// case with the logging aspect (AOP-01), wraps each game's moves, undos and
/// redos so that a match's end saves its progress (APP-09), gives each
/// game's presenter its input and view-model mappers, gives Merge's and
/// Fit's screens undo controls and Lines' screen plain match controls,
/// lists the games on the home screen and starts the app behind the
/// cold-start splash, which shows while all of it is set up.
///
/// It also connects the games to the backend: each game's save is followed
/// by a sync of its progress (`SyncProgressAfterSaveUseCase`), and every game's
/// progress is synced once at launch, without waiting for it. Each game's
/// gateway gets that game's mark mapper. With nobody signed in, a sync
/// fails at once without calling the backend; offline, it fails and the
/// game plays on. The home screen's account button opens the account
/// screen, where a player registers, signs in (which syncs every game at
/// once) or signs out; its leaderboard button opens the leaderboard
/// screen, with one `RankedGame` per game: its reader, its label and, for
/// Fit, its levels.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The cold-start splash shows at once and stays while the app below is
  // set up, and no shorter than its own minimum; it plays only here, when
  // the process starts.
  runApp(ColdStartSplash(look: GameTheme.neonArcade, app: _setUpApp()));
}

/// Sets up the app, as [main] describes it, and returns it to show.
Future<Widget> _setUpApp() async {
  // The bundled fonts' license joins the packages' on the settings
  // screen's license page, as the SIL Open Font License asks.
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Fredoka', 'Nunito'], text);
  });
  // A puzzle board reads best upright: the app stays in portrait.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final appFolder = await getApplicationSupportDirectory();
  final progress = JsonFileProgressRepository(
    '${appFolder.path}${Platform.pathSeparator}progress',
  );
  const logger = ConsoleLogger();
  final clock = StopwatchClock();
  final loadProgress = LoggedUseCase(
    LoadProgressUseCase(progress),
    logger,
    clock,
    name: 'LoadProgress',
  );
  final seeds = Random.secure();

  // The backend: its URL comes from the build, never from the adapters; a
  // debug build calls this computer and any other build the deployed backend
  // (`flutter run --dart-define=HEXA_API_BASE_URL=http://10.0.2.2:3000` on
  // the Android emulator, whose 10.0.2.2 is the computer running it).
  final api = BackendApi.connectedTo(Uri.parse(_apiBaseUrl));
  final tokens = JsonFileTokenStore(
    '${appFolder.path}${Platform.pathSeparator}auth'
    '${Platform.pathSeparator}token.json',
  );

  const geometry = HexGeometry();
  const linesGame = LinesFactory(geometry);
  const mergeGame = MergeFactory(geometry);
  const layout = HexBoardLayout();

  // Each game's active match: the start use case holds it, and the game's
  // other use cases act on it, so no screen or presenter holds a session.
  final linesMatch =
      InMemoryActiveMatch<
        GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
      >();
  final mergeMatch =
      InMemoryActiveMatch<
        UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
      >();
  final fitMatch =
      InMemoryActiveMatch<
        UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
      >();

  // Lines and Merge keep the match the player leaves unfinished, one JSON
  // file each, in the game's own format (LIN-13, MRG-13). Each game's
  // converter reaches its match's history: Merge's session's own, and for
  // Lines, which has no undo, an empty one. One store per file, so its
  // writes run in turn.
  final matchesFolder = '${appFolder.path}${Platform.pathSeparator}matches';
  final linesSaves = JsonFileSavedMatchRepository(
    '$matchesFolder${Platform.pathSeparator}lines_match.json',
    LinesSavedMatchJsonMapper(linesGame, geometry),
  );
  final mergeSaves = JsonFileSavedMatchRepository(
    '$matchesFolder${Platform.pathSeparator}merge_match.json',
    MergeSavedMatchJsonMapper(mergeGame, geometry),
  );
  final linesConverter = SavedMatchConverter(
    linesGame,
    clock,
    (_) =>
        CommandHistory<
          MoveCommand<PieceColor, PlacePiece, LinesState, ILinesEvent>
        >(),
  );
  final mergeConverter = SavedMatchConverter(
    mergeGame,
    clock,
    (session) => session.history,
  );
  // Keeping a game's match after each action it accepts (LIN-13, MRG-13):
  // saved, or cleared once won. Logged like every use case, so the
  // KeepMatchAfterActionUseCase around each action catches a failed keep
  // silently.
  final keepLines = LoggedUseCase(
    KeepMatchUseCase(linesMatch, linesConverter, linesSaves),
    logger,
    clock,
    name: 'KeepMatch',
  );
  final keepMerge = LoggedUseCase(
    KeepMatchUseCase(mergeMatch, mergeConverter, mergeSaves),
    logger,
    clock,
    name: 'KeepMatch',
  );

  // The settings and the audio (Facade pattern): the mixer starts with the
  // music and the sounds muted when the player muted them last time
  // (APP-10), each on its own, and plays on the
  // device through audioplayers. Each screen plays the music of its context.
  final settingsStore = JsonFileSettingsRepository(
    '${appFolder.path}${Platform.pathSeparator}settings.json',
  );
  final loadSettings = LoggedUseCase(
    LoadSettingsUseCase(settingsStore),
    logger,
    clock,
    name: 'LoadSettings',
  );
  final saveSettings = LoggedUseCase(
    SaveSettingsUseCase(settingsStore),
    logger,
    clock,
    name: 'SaveSettings',
  );
  final settings = await loadSettings.execute(const CurrentSettingsRequest());
  final audio = AudioMixer(
    AudioPlayersOutput(),
    musicMuted: settings.musicMuted,
    soundsMuted: settings.soundsMuted,
  );
  // The visual effects follow the kept setting from the start, and change
  // at once when the settings screen switches them (a Proxy cell style and
  // the floor listen to [effects]).
  final effects = EffectsSwitch(on: settings.effects);
  final look = GameTheme.neonArcade.withEffects(effects.effects);
  // The gesture help follows the kept setting from the start, and the
  // settings screen switches it for every match opened after. Each game's
  // help shows the gesture that game is played with.
  final gestureHelp = GestureHelpSwitch(on: settings.gestureHelp);
  // The texts follow the kept language from the start (APP-11): the phone's
  // when the player chose none, and change at once when the settings
  // screen picks another. The presenters read theirs from [texts].
  final language = LanguageSwitch(
    LanguageView.of(settings.language),
    phone: WidgetsBinding.instance.platformDispatcher.locales,
  );
  // The app lives as long as the binding, so the switch is never removed.
  WidgetsBinding.instance.addObserver(language);
  final texts = LocalizedTexts(language.locale);
  final dragHelp = GestureHelp(
    gesture: DragGesture(
      look: look,
      caption: (texts) => texts.dragPieceOntoBoard,
    ),
    on: gestureHelp.on,
  );
  final swipeHelp = GestureHelp(
    gesture: SwipeGesture(
      look: look,
      caption: (texts) => texts.swipeSixDirections,
    ),
    on: gestureHelp.on,
  );
  final fitHelp = GestureHelp(
    gesture: DragGesture(
      look: look,
      caption: (texts) => texts.dragPieceIntoPlace,
    ),
    on: gestureHelp.on,
  );
  final music = ScreenMusic(audio);
  const menuTrack = MusicTrack('menu');

  // The match's observers (Observer pattern): each game's choreographer
  // turns its moves into the steps its screen shows, the sound observer
  // plays the match's own sounds and the failure logger reports an observer
  // that throws.
  const linesTrack = MusicTrack('lines');
  const mergeTrack = MusicTrack('merge');
  const fitTrack = MusicTrack('fit');
  final linesSounds = <IObserver<IMatchEvent>>[
    MatchSoundObserver(audio, linesTrack),
  ];
  final mergeSounds = <IObserver<IMatchEvent>>[
    MatchSoundObserver(audio, mergeTrack),
  ];
  final fitSounds = <IObserver<IMatchEvent>>[
    MatchSoundObserver(audio, fitTrack),
  ];
  const observerFailures = <IObserver<ListenerFailed>>[
    ObserverFailureLogger(logger),
  ];
  final linesChoreographer = LinesChoreographer();
  final mergeChoreographer = MergeChoreographer();
  final fitChoreographer = FitChoreographer();

  // The start deals a new match and keeps it at once, so "new game" and
  // "retry" replace the kept match; opening the game brings the kept match
  // back, or runs that start when none is kept.
  final startLines = KeepMatchAfterActionUseCase(
    LoggedUseCase(
      StartGameUseCase(
        linesGame,
        clock,
        linesMatch,
        SessionObservers(
          turns: [linesChoreographer],
          match: linesSounds,
          failures: observerFailures,
        ),
      ),
      logger,
      clock,
      name: 'StartGame',
    ),
    keepLines,
  );
  final openLines = LoggedUseCase(
    OpenGameUseCase(
      linesSaves,
      linesConverter,
      linesMatch,
      startLines,
      SessionObservers(
        turns: [linesChoreographer],
        match: linesSounds,
        failures: observerFailures,
      ),
    ),
    logger,
    clock,
    name: 'OpenGame',
  );
  final startMerge = KeepMatchAfterActionUseCase(
    LoggedUseCase(
      StartGameUseCase(
        mergeGame,
        clock,
        mergeMatch,
        SessionObservers(
          turns: [mergeChoreographer],
          match: mergeSounds,
          failures: observerFailures,
        ),
      ),
      logger,
      clock,
      name: 'StartGame',
    ),
    keepMerge,
  );
  final openMerge = LoggedUseCase(
    OpenGameUseCase(
      mergeSaves,
      mergeConverter,
      mergeMatch,
      startMerge,
      SessionObservers(
        turns: [mergeChoreographer],
        match: mergeSounds,
        failures: observerFailures,
      ),
    ),
    logger,
    clock,
    name: 'OpenGame',
  );

  // Fit: its levels in use are the newer of the bundled file and the copy
  // last downloaded from the backend (FIT-18), read by the generic catalog
  // with Fit's mapper. Each level's match starts through the logged
  // StartGameUseCase this function builds for the level's factory.
  const fitGame = FitFactory.id;
  const fitLevelMapper = FitLevelJsonMapper(geometry);
  final fitLevelCopies = JsonFileLevelCopyRepository(
    '${appFolder.path}${Platform.pathSeparator}levels'
    '${Platform.pathSeparator}${fitGame.value}.json',
    await rootBundle.loadString('assets/levels/fit.json'),
  );
  final fitLevels = JsonLevelCatalog(
    (await fitLevelCopies.current()).records,
    fitLevelMapper,
  );
  final refreshFitLevels = LoggedUseCase(
    RefreshLevelsUseCase(
      HttpLevelGateway(api, fitGame, fitLevelMapper),
      fitLevelCopies,
    ),
    logger,
    clock,
    name: 'RefreshLevels',
  );
  final listFitLevels = LoggedUseCase(
    ListLevelsUseCase(fitLevels, progress),
    logger,
    clock,
    name: 'ListLevels',
  );
  final startFitLevel = LoggedUseCase(
    StartLevelUseCase(
      fitLevels,
      const FitLevelFactorySource(geometry),
      (factory) => LoggedUseCase(
        StartGameUseCase(
          factory,
          clock,
          fitMatch,
          SessionObservers(
            turns: [fitChoreographer],
            match: fitSounds,
            failures: observerFailures,
          ),
        ),
        logger,
        clock,
        name: 'StartGame',
      ),
    ),
    logger,
    clock,
    name: 'StartLevel',
  );
  // Lines' progress on the backend: its marks carry the high score only.
  final syncLines = LoggedUseCase(
    SyncProgressUseCase(
      progress,
      tokens,
      HttpProgressSyncGateway(api, const HighScoreMarkMapper()),
      linesGame.gameId,
      linesGame.createProgressModel(),
    ),
    logger,
    clock,
    name: 'SyncProgress',
  );
  final saveLines = SyncProgressAfterSaveUseCase(
    LoggedUseCase(
      SaveProgressUseCase(
        progress,
        linesGame.gameId,
        linesGame.createProgressModel(),
      ),
      logger,
      clock,
      name: 'SaveProgress',
    ),
    syncLines,
  );
  // Merge's marks carry the high score, like Lines'.
  final syncMerge = LoggedUseCase(
    SyncProgressUseCase(
      progress,
      tokens,
      HttpProgressSyncGateway(api, const HighScoreMarkMapper()),
      mergeGame.gameId,
      mergeGame.createProgressModel(),
    ),
    logger,
    clock,
    name: 'SyncProgress',
  );
  final saveMerge = SyncProgressAfterSaveUseCase(
    LoggedUseCase(
      SaveProgressUseCase(
        progress,
        mergeGame.gameId,
        mergeGame.createProgressModel(),
      ),
      logger,
      clock,
      name: 'SaveProgress',
    ),
    syncMerge,
  );
  // Fit's marks carry each level's stars and time.
  final syncFit = LoggedUseCase(
    SyncProgressUseCase(
      progress,
      tokens,
      HttpProgressSyncGateway(api, const LevelStarsMarkMapper()),
      fitGame,
      const LevelStarsProgress(),
    ),
    logger,
    clock,
    name: 'SyncProgress',
  );
  final saveFit = SyncProgressAfterSaveUseCase(
    LoggedUseCase(
      SaveProgressUseCase(progress, fitGame, const LevelStarsProgress()),
      logger,
      clock,
      name: 'SaveProgress',
    ),
    syncFit,
  );

  // A best that cannot be written (a full disk, say) is kept in the game's
  // pending saves, in memory, and saved again by the retry below, silently,
  // so the move that ended the match completes normally (APP-09). Each
  // retry that works is followed by the usual sync, since `saveLines`,
  // `saveMerge` and `saveFit` already include it.
  final pendingLines = InMemoryPendingSaves();
  final pendingMerge = InMemoryPendingSaves();
  final pendingFit = InMemoryPendingSaves();
  final retryLines = RetryProgressSaveUseCase(saveLines, pendingLines);
  final retryMerge = RetryProgressSaveUseCase(saveMerge, pendingMerge);
  final retryFit = RetryProgressSaveUseCase(saveFit, pendingFit);

  // Each game's actions over its own match. A move, an undo or a redo can
  // end a match, so each one saves the game's progress when it does. Lines
  // has no undo: its match is not undoable, so an undo over it would not
  // compile (§3.2). For Lines and Merge, every action that changes the
  // match (a move, an undo, a redo, a pause) also keeps it. The progress is
  // saved first and the match is kept or forgotten after it. The progress
  // save never throws (a failed save is retried silently), so the match is
  // always kept as the screen shows it. The sync that follows a
  // progress save is not waited for, so neither step waits for the network.
  final playLines = KeepMatchAfterActionUseCase(
    SaveProgressOnMatchEndUseCase(
      LoggedUseCase(
        ApplyMoveUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
          linesMatch,
        ),
        logger,
        clock,
        name: 'ApplyMove',
      ),
      retryLines,
    ),
    keepLines,
  );
  final pauseLines = KeepMatchAfterActionUseCase(
    LoggedUseCase(
      PauseGameUseCase(linesMatch),
      logger,
      clock,
      name: 'PauseGame',
    ),
    keepLines,
  );
  final resumeLines = LoggedUseCase(
    ResumeGameUseCase(linesMatch),
    logger,
    clock,
    name: 'ResumeGame',
  );
  final readLines = LoggedUseCase(
    ReadMatchUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
      linesMatch,
    ),
    logger,
    clock,
    name: 'ReadMatch',
  );
  // The clock's read runs once a second, so it is left out of the logging
  // aspect: it would only fill the log.
  final readElapsedLines = ReadElapsedTimeUseCase(linesMatch);

  final playMerge = KeepMatchAfterActionUseCase(
    SaveProgressOnMatchEndUseCase(
      LoggedUseCase(
        ApplyMoveUseCase<MergeTile, SlideMove, MergeState, IMergeEvent>(
          mergeMatch,
        ),
        logger,
        clock,
        name: 'ApplyMove',
      ),
      retryMerge,
    ),
    keepMerge,
  );
  final undoMerge = KeepMatchAfterActionUseCase(
    SaveProgressOnMatchEndUseCase(
      LoggedUseCase(
        UndoMoveUseCase(mergeMatch),
        logger,
        clock,
        name: 'UndoMove',
      ),
      retryMerge,
    ),
    keepMerge,
  );
  final redoMerge = KeepMatchAfterActionUseCase(
    SaveProgressOnMatchEndUseCase(
      LoggedUseCase(
        RedoMoveUseCase(mergeMatch),
        logger,
        clock,
        name: 'RedoMove',
      ),
      retryMerge,
    ),
    keepMerge,
  );
  final pauseMerge = KeepMatchAfterActionUseCase(
    LoggedUseCase(
      PauseGameUseCase(mergeMatch),
      logger,
      clock,
      name: 'PauseGame',
    ),
    keepMerge,
  );
  // A resume is kept too: "Keep playing" resumes a won match, whose saved
  // match the win deleted, so it must be written again at once (MRG-14).
  final resumeMerge = KeepMatchAfterActionUseCase(
    LoggedUseCase(
      ResumeGameUseCase(mergeMatch),
      logger,
      clock,
      name: 'ResumeGame',
    ),
    keepMerge,
  );
  final readMerge = LoggedUseCase(
    ReadMatchUseCase<MergeTile, SlideMove, MergeState, IMergeEvent>(mergeMatch),
    logger,
    clock,
    name: 'ReadMatch',
  );
  final readElapsedMerge = ReadElapsedTimeUseCase(mergeMatch);

  final playFit = SaveProgressOnMatchEndUseCase(
    LoggedUseCase(
      ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(fitMatch),
      logger,
      clock,
      name: 'ApplyMove',
    ),
    retryFit,
  );
  final undoFit = SaveProgressOnMatchEndUseCase(
    LoggedUseCase(UndoMoveUseCase(fitMatch), logger, clock, name: 'UndoMove'),
    retryFit,
  );
  final redoFit = SaveProgressOnMatchEndUseCase(
    LoggedUseCase(RedoMoveUseCase(fitMatch), logger, clock, name: 'RedoMove'),
    retryFit,
  );
  final pauseFit = LoggedUseCase(
    PauseGameUseCase(fitMatch),
    logger,
    clock,
    name: 'PauseGame',
  );
  final resumeFit = LoggedUseCase(
    ResumeGameUseCase(fitMatch),
    logger,
    clock,
    name: 'ResumeGame',
  );
  final readFit = LoggedUseCase(
    ReadMatchUseCase<PieceId, FitPlacement, FitState, IFitEvent>(fitMatch),
    logger,
    clock,
    name: 'ReadMatch',
  );
  final readElapsedFit = ReadElapsedTimeUseCase(fitMatch);

  // A full re-send at launch, so bests saved offline reach the backend. It
  // is not awaited: the menu never waits for the network. A sync that
  // throws (a corrupt progress file, say) was logged by its LoggedUseCase,
  // so the error stops here and is never an uncaught error.
  for (final sync in [syncLines, syncMerge, syncFit]) {
    unawaited(
      sync
          .execute(const CurrentProgressRequest())
          .then<void>((_) {}, onError: (Object _) {}),
    );
  }

  // Fit's levels are asked for at launch the same way, not awaited and
  // with nobody signed in; newer levels are kept for the next launch
  // (FIT-18). A refresh that throws was logged by its LoggedUseCase.
  unawaited(
    refreshFitLevels
        .execute(const CurrentLevelsRequest())
        .then<void>((_) {}, onError: (Object _) {}),
  );

  // The silent retry of the bests that could not be saved (the member chose
  // "10 seconds, and silent"): every 10 seconds, when the app is hidden (the
  // last moment a phone surely lets it run) and when it comes back. Nothing
  // is awaited and the player sees nothing. A game's retry runs only while
  // it holds a pending best, so its LoggedUseCase writes nothing every 10
  // seconds; it logs a run that gives a best up. That failure was logged,
  // so the handler stops it. A game's run is skipped while its last one is
  // still going, so two runs never retry the same best at once.
  void Function() savePendingOf(
    IPendingSaves pending,
    IUseCase<GameResult, Progress> gameSave,
  ) {
    var running = false;
    final save = LoggedUseCase(
      SavePendingProgressUseCase(pending, gameSave),
      logger,
      clock,
      name: 'SavePendingProgress',
    );
    return () {
      if (running || !pending.hasPending) return;
      running = true;
      unawaited(
        save
            .execute(const CurrentProgressRequest())
            .then<void>((_) {}, onError: (Object _) {})
            .whenComplete(() => running = false),
      );
    };
  }

  final savePendingRuns = [
    savePendingOf(pendingLines, saveLines),
    savePendingOf(pendingMerge, saveMerge),
    savePendingOf(pendingFit, saveFit),
  ];
  void savePendingProgress() {
    for (final run in savePendingRuns) {
      run();
    }
  }

  Timer.periodic(const Duration(seconds: 10), (_) => savePendingProgress());
  // The listener registers itself with the app's binding, which keeps it
  // for the whole run.
  AppLifecycleListener(
    onHide: savePendingProgress,
    onResume: savePendingProgress,
  );

  // The player's account, for the whole suite: signing in or registering
  // keeps the token and the username, and then syncs every game's
  // progress; signing out forgets both. The account button and the account
  // screen each get their own presenter over the same use cases.
  final names = JsonFilePlayerNameStore(
    '${appFolder.path}${Platform.pathSeparator}auth'
    '${Platform.pathSeparator}player.json',
  );
  final auth = HttpAuthGateway(api);
  final syncs = [syncLines, syncMerge, syncFit];
  final readSession = LoggedUseCase(
    ReadSessionUseCase(tokens, names),
    logger,
    clock,
    name: 'ReadSession',
  );
  // Login and registration keep the player in one user context, its token
  // and name together.
  final user = StoredUserContext(tokens, names);
  final login = SyncProgressAfterSignInUseCase(
    LoggedUseCase(LogInUseCase(auth, user), logger, clock, name: 'Login'),
    syncs,
  );
  final register = SyncProgressAfterSignInUseCase(
    LoggedUseCase(
      RegisterPlayerUseCase(auth, user),
      logger,
      clock,
      name: 'RegisterPlayer',
    ),
    syncs,
  );
  final signOut = LoggedUseCase(
    // It reads the session again once done, unlogged, so the sign-out logs
    // one line pair with the session it leaves.
    SignOutUseCase(tokens, names, ReadSessionUseCase(tokens, names)),
    logger,
    clock,
    name: 'SignOut',
  );
  AccountPresenter accountPresenter(IAccountView view) => AccountPresenter(
    readSession: readSession,
    login: login,
    register: register,
    signOut: signOut,
    view: view,
    texts: texts,
  );

  // The leaderboards: one reader per game with that game's mark mapper,
  // and one label per game for its plays. Fit is ranked per level, in the
  // order of its level catalog; Lines and Merge overall.
  LoggedUseCase<LeaderboardRequest, RemoteResult<Leaderboard>> readLeaderboard(
    IMarkMapper marks,
  ) => LoggedUseCase(
    ReadLeaderboardUseCase(HttpLeaderboardReader(api, marks)),
    logger,
    clock,
    name: 'ReadLeaderboard',
  );
  final rankedGames = [
    RankedGame(
      title: 'Hexa Lines',
      gameId: linesGame.gameId,
      read: readLeaderboard(const HighScoreMarkMapper()),
      label: const HighScoreResultLabel(),
    ),
    RankedGame(
      title: 'Hexa Merge',
      gameId: mergeGame.gameId,
      read: readLeaderboard(const HighScoreMarkMapper()),
      label: const HighScoreResultLabel(),
    ),
    RankedGame(
      title: 'Hexa Fit',
      gameId: fitGame,
      read: readLeaderboard(const LevelStarsMarkMapper()),
      label: const LevelStarsResultLabel(),
      levels: () async => [
        for (final level in await listFitLevels.execute(fitGame)) level.levelId,
      ],
    ),
  ];

  return HexaBlockApp(
    look: look,
    locale: language.locale,
    homePresenterFor: (view) => HomePresenter(
      loadSettings,
      saveSettings,
      view,
      // Each game's featured card: what its own use cases can tell.
      cards: {
        linesGame.gameId.value: HighScoreCard(
          loadProgress,
          linesGame.gameId,
          texts,
        ),
        mergeGame.gameId.value: HighScoreCard(
          loadProgress,
          mergeGame.gameId,
          texts,
          goal: Optional.of(MergeRules.standardTarget),
        ),
        fitGame.value: LevelsCard(
          listFitLevels,
          fitGame,
          texts,
          maxStars: FitScoring.maxStars,
        ),
      },
    ),
    settings: (_) => SettingsScreen(
      look: look,
      presenterFor: (view) => SettingsPresenter(
        loadSettings,
        saveSettings,
        audio,
        effects,
        gestureHelp,
        language,
        view,
      ),
    ),
    music: music,
    menuTrack: menuTrack,
    homeTopActions: [
      LeaderboardButton(
        look: look,
        open: (_) => LeaderboardScreen(
          look: look,
          presenterFor: (view) => LeaderboardPresenter(
            games: rankedGames,
            readSession: readSession,
            view: view,
            texts: texts,
          ),
        ),
      ),
    ],
    homeNavActions: [
      AccountButton(
        color: look.mutedText,
        presenterFor: accountPresenter,
        open: (_) => AccountScreen(look: look, presenterFor: accountPresenter),
      ),
    ],
    games: [
      GameEntry(
        id: linesGame.gameId.value,
        title: 'Hexa Lines',
        color: linesPalette[4],
        // Lines' own board, radius 4, with a few pieces placed.
        previewCells: _previewCells(layout, _hexagonOf(4)),
        previewFills: {
          for (final c in const [
            HexCoord(0, 0),
            HexCoord(1, 0),
            HexCoord(2, 0),
          ])
            CellKey(c): linesPalette[4],
          for (final c in const [HexCoord(-2, 1), HexCoord(-1, 1)])
            CellKey(c): linesPalette[1],
          for (final c in const [
            HexCoord(1, -2),
            HexCoord(2, -2),
            HexCoord(1, -1),
          ])
            CellKey(c): linesPalette[3],
          for (var q = -1; q <= 3; q++)
            CellKey(HexCoord(q, -3)): linesPalette[5],
          for (final c in const [
            HexCoord(-3, 2),
            HexCoord(-2, 2),
            HexCoord(-3, 3),
          ])
            CellKey(c): linesPalette[2],
          const CellKey(HexCoord(0, 3)): linesPalette[0],
        },
        // Its presenter starts the game's music once the match is read,
        // lowered when the match reopens paused (APP-10).
        open: (_) => LinesScreen(
          look: look,
          pieces: linesPalette,
          help: dragHelp,
          showBest: (view) => HighScorePresenter(
            loadProgress,
            linesGame.gameId,
            view,
          ).refresh(),
          startMatch: (view) => MatchPresenter.start(
            open: () => openLines.execute(
              StartGameRequest(seed: seeds.nextInt(1 << 32)),
            ),
            restart: () => startLines.execute(
              StartGameRequest(seed: seeds.nextInt(1 << 32)),
            ),
            play: playLines,
            pause: pauseLines,
            resume: resumeLines,
            read: readLines,
            elapsed: readElapsedLines,
            inputMapper: const LinesInputMapper(),
            mapper: const LinesViewModelMapper(layout),
            view: view,
            beats: linesChoreographer,
            audio: audio,
            music: linesTrack,
          ),
        ),
      ),
      GameEntry(
        id: mergeGame.gameId.value,
        title: 'Hexa Merge',
        color: mergePalette[7],
        // Merge's own board, radius 2, with a few numbered tiles.
        previewCells: _previewCells(layout, _hexagonOf(2)),
        previewFills: {
          const CellKey(HexCoord(-1, 0)): mergePalette[0],
          const CellKey(HexCoord(1, -1)): mergePalette[1],
          const CellKey(HexCoord(0, 1)): mergePalette[2],
          const CellKey(HexCoord(1, 1)): mergePalette[3],
          const CellKey(HexCoord(-2, 2)): mergePalette[0],
          const CellKey(HexCoord(2, -2)): mergePalette[5],
        },
        previewLabels: {
          const CellKey(HexCoord(-1, 0)): '2',
          const CellKey(HexCoord(1, -1)): '4',
          const CellKey(HexCoord(0, 1)): '8',
          const CellKey(HexCoord(1, 1)): '16',
          const CellKey(HexCoord(-2, 2)): '2',
          const CellKey(HexCoord(2, -2)): '64',
        },
        // Its presenter starts the game's music once the match is read,
        // lowered when the match reopens paused (APP-10).
        open: (_) => MergeScreen(
          look: look,
          tiles: mergePalette,
          help: swipeHelp,
          showBest: (view) => HighScorePresenter(
            loadProgress,
            mergeGame.gameId,
            view,
          ).refresh(),
          startMatch: (view) async => UndoControls(
            await MatchPresenter.start(
              open: () => openMerge.execute(
                StartGameRequest(seed: seeds.nextInt(1 << 32)),
              ),
              restart: () => startMerge.execute(
                StartGameRequest(seed: seeds.nextInt(1 << 32)),
              ),
              play: playMerge,
              pause: pauseMerge,
              resume: resumeMerge,
              read: readMerge,
              elapsed: readElapsedMerge,
              // Both mappers get the same directions, so a direction's
              // index names the same one in the view model and the move.
              inputMapper: MergeInputMapper(geometry.directions),
              mapper: MergeViewModelMapper(layout, geometry.directions),
              view: view,
              beats: mergeChoreographer,
              audio: audio,
              music: mergeTrack,
            ),
            undoMerge,
            redoMerge,
          ),
        ),
      ),
      GameEntry(
        id: fitGame.value,
        title: 'Hexa Fit',
        color: fitPalette[0],
        // Level 6's figure in play: three of its four pieces placed, as
        // its own pieces tile it; the last piece's cells still empty.
        previewCells: _previewCells(
          layout,
          _fitPreview.expand((piece) => piece),
        ),
        previewFills: {
          for (var piece = 0; piece < 3; piece++)
            for (final c in _fitPreview[piece]) CellKey(c): fitPalette[piece],
        },
        open: (_) => music.play(
          menuTrack,
          LevelGridScreen(
            look: look,
            title: 'Hexa Fit',
            presenterFor: (view) =>
                LevelGridPresenter(listFitLevels, fitGame, view),
            levelScreen: (level, nextLabel, onNext) => music.play(
              fitTrack,
              FitScreen(
                look: look,
                pieces: fitPalette,
                help: fitHelp,
                level: level.number,
                startMatch: (view) async => UndoControls(
                  await MatchPresenter.start(
                    // A Fit level keeps no unfinished match: opening and
                    // retrying both start the level.
                    open: () => startFitLevel.execute(level.levelId),
                    restart: () => startFitLevel.execute(level.levelId),
                    play: playFit,
                    pause: pauseFit,
                    resume: resumeFit,
                    read: readFit,
                    elapsed: readElapsedFit,
                    inputMapper: const FitInputMapper(),
                    mapper: FitViewModelMapper(
                      layout,
                      turns: geometry.directions.length,
                    ),
                    view: view,
                    beats: fitChoreographer,
                    audio: audio,
                    music: fitTrack,
                  ),
                  undoFit,
                  redoFit,
                ),
                nextLabel: nextLabel,
                onNext: onNext,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Where the backend is served, from the build's
/// `--dart-define=HEXA_API_BASE_URL=<url>`. When the build names none, a
/// debug build uses a backend running on this computer, and any other build
/// (release or profile, run on a phone) the deployed backend.
const _apiBaseUrl = String.fromEnvironment(
  'HEXA_API_BASE_URL',
  defaultValue: kDebugMode
      ? 'http://localhost:3000'
      : 'https://hexablock-api-pro5.onrender.com',
);

/// The cells at [coords], laid out by [layout], for a home screen preview.
List<CellView> _previewCells(
  HexBoardLayout layout,
  Iterable<HexCoord> coords,
) => [
  for (final coord in coords)
    CellView(CellKey(coord), Polygon(layout.cornersOf(coord))),
];

/// Every cell of a hexagonal board of [radius].
Iterable<HexCoord> _hexagonOf(int radius) sync* {
  for (var r = -radius; r <= radius; r++) {
    for (var q = -radius; q <= radius; q++) {
      if ((q + r).abs() <= radius) yield HexCoord(q, r);
    }
  }
}

/// Fit level 6's figure (`fit-06` in `assets/levels/fit.json`) tiled by
/// its four pieces, piece by piece.
const List<List<HexCoord>> _fitPreview = [
  [
    HexCoord(-1, 1),
    HexCoord(0, 0),
    HexCoord(1, -1),
    HexCoord(1, 0),
    HexCoord(2, -1),
  ],
  [HexCoord(-2, 1), HexCoord(-1, 0)],
  [HexCoord(2, 0), HexCoord(2, 1), HexCoord(1, 1)],
  [HexCoord(0, -1), HexCoord(1, -2)],
];
