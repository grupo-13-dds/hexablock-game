import 'dart:io';
import 'dart:math';

import 'package:adapters/clock/stopwatch_clock.dart';
import 'package:adapters/logging/console_logger.dart';
import 'package:adapters/mappers/fit_level_json_mapper.dart';
import 'package:adapters/presenters/fit/fit_view_model_mapper.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/levels/level_grid_presenter.dart';
import 'package:adapters/presenters/lines/lines_view_model_mapper.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/presenters/merge/merge_view_model_mapper.dart';
import 'package:adapters/repositories/json_file_progress_repository.dart';
import 'package:adapters/repositories/json_level_catalog.dart';
import 'package:application/aspects/logged_use_case.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/list_levels_use_case.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/redo_move_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:application/use_cases/start_level_use_case.dart';
import 'package:application/use_cases/undo_move_use_case.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/level_stars_progress.dart';
import 'package:domain/variants/fit/fit_level_factory_source.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/lines/color.dart' as lines;
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'hexablock_app.dart';
import 'screens/fit_screen.dart';
import 'screens/level_grid_screen.dart';
import 'screens/lines_screen.dart';
import 'screens/merge_screen.dart';
import 'widgets/game_entry.dart';

/// The composition root: the only place that names concrete classes. It
/// picks each game's factory, grid and layout, builds the adapters, wraps
/// every use case with the logging aspect (AOP-01), lists the games on the
/// home screen and starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appFolder = await getApplicationSupportDirectory();
  final progress = JsonFileProgressRepository(
    '${appFolder.path}${Platform.pathSeparator}progress',
  );
  const logger = ConsoleLogger();
  final clock = StopwatchClock();
  final seeds = Random.secure();

  const geometry = HexGeometry();
  const linesGame = LinesFactory(geometry);
  const mergeGame = MergeFactory(geometry);
  const layout = HexBoardLayout();
  final startLines = LoggedUseCase(
    StartGameUseCase(linesGame, clock),
    logger,
    name: 'StartGame',
  );
  final startMerge = LoggedUseCase(
    StartGameUseCase(mergeGame, clock),
    logger,
    name: 'StartGame',
  );

  // Fit: its levels come from the bundled file, read by the generic catalog
  // with Fit's mapper. The game id is the one FitFactory gives its matches.
  const fitGame = GameId('fit');
  final fitLevels = JsonLevelCatalog(
    await rootBundle.loadString('assets/levels/fit.json'),
    const FitLevelJsonMapper(geometry),
  );
  final listFitLevels = LoggedUseCase(
    ListLevelsUseCase(fitLevels, progress),
    logger,
    name: 'ListLevels',
  );
  final startFitLevel = LoggedUseCase(
    StartLevelUseCase(fitLevels, const FitLevelFactorySource(geometry), clock),
    logger,
    name: 'StartLevel',
  );
  final undoMove = LoggedUseCase(
    const UndoMoveUseCase(),
    logger,
    name: 'UndoMove',
  );
  final redoMove = LoggedUseCase(
    const RedoMoveUseCase(),
    logger,
    name: 'RedoMove',
  );

  runApp(
    HexaBlockApp(
      games: [
        GameEntry(
          title: 'Hexa Lines',
          open: (_) => LinesScreen(
            startMatch: (view) => MatchPresenter.start(
              startGame: () => startLines.execute(
                StartGameRequest(seed: seeds.nextInt(1 << 32)),
              ),
              applyMove: LoggedUseCase(
                ApplyMoveUseCase<lines.Color, PlacePiece, LinesState>(),
                logger,
                name: 'ApplyMove',
              ),
              pause: LoggedUseCase(
                PauseGameUseCase(),
                logger,
                name: 'PauseGame',
              ),
              resume: LoggedUseCase(
                ResumeGameUseCase(),
                logger,
                name: 'ResumeGame',
              ),
              saveProgress: LoggedUseCase(
                SaveProgressUseCase(
                  progress,
                  linesGame.gameId,
                  linesGame.createProgressModel(),
                ),
                logger,
                name: 'SaveProgress',
              ),
              mapper: const LinesViewModelMapper(layout),
              view: view,
            ),
          ),
        ),
        GameEntry(
          title: 'Hexa Merge',
          open: (_) => MergeScreen(
            undo: (session) => undoMove.execute(session),
            redo: (session) => redoMove.execute(session),
            startMatch: (view) => MatchPresenter.start(
              startGame: () => startMerge.execute(
                StartGameRequest(seed: seeds.nextInt(1 << 32)),
              ),
              applyMove: LoggedUseCase(
                ApplyMoveUseCase<MergeTile, SlideMove, MergeState>(),
                logger,
                name: 'ApplyMove',
              ),
              pause: LoggedUseCase(
                PauseGameUseCase(),
                logger,
                name: 'PauseGame',
              ),
              resume: LoggedUseCase(
                ResumeGameUseCase(),
                logger,
                name: 'ResumeGame',
              ),
              saveProgress: LoggedUseCase(
                SaveProgressUseCase(
                  progress,
                  mergeGame.gameId,
                  mergeGame.createProgressModel(),
                ),
                logger,
                name: 'SaveProgress',
              ),
              mapper: MergeViewModelMapper(layout, geometry.directions),
              view: view,
            ),
          ),
        ),
        GameEntry(
          title: 'Hexa Fit',
          open: (_) => LevelGridScreen(
            title: 'Hexa Fit',
            presenterFor: (view) =>
                LevelGridPresenter(listFitLevels, fitGame, view),
            levelScreen: (level, nextLabel, onNext) => FitScreen(
              title: 'Level ${level.number}',
              startMatch: (view) => MatchPresenter.start(
                startGame: () => startFitLevel.execute(level.levelId),
                applyMove: LoggedUseCase(
                  ApplyMoveUseCase<PieceId, FitPlacement, FitState>(),
                  logger,
                  name: 'ApplyMove',
                ),
                pause: LoggedUseCase(
                  PauseGameUseCase(),
                  logger,
                  name: 'PauseGame',
                ),
                resume: LoggedUseCase(
                  ResumeGameUseCase(),
                  logger,
                  name: 'ResumeGame',
                ),
                saveProgress: LoggedUseCase(
                  SaveProgressUseCase(
                    progress,
                    fitGame,
                    const LevelStarsProgress(),
                  ),
                  logger,
                  name: 'SaveProgress',
                ),
                mapper: FitViewModelMapper(
                  layout,
                  turns: geometry.directions.length,
                ),
                view: view,
              ),
              undo: (session) => undoMove.execute(session),
              redo: (session) => redoMove.execute(session),
              nextLabel: nextLabel,
              onNext: onNext,
            ),
          ),
        ),
      ],
    ),
  );
}
