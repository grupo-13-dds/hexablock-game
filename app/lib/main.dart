import 'dart:io';
import 'dart:math';

import 'package:adapters/clock/stopwatch_clock.dart';
import 'package:adapters/logging/console_logger.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/lines/lines_view_model_mapper.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/presenters/merge/merge_view_model_mapper.dart';
import 'package:adapters/repositories/json_file_progress_repository.dart';
import 'package:application/aspects/logged_use_case.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/redo_move_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:application/use_cases/undo_move_use_case.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/lines/color.dart' as lines;
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'hexablock_app.dart';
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
              startGame: LoggedUseCase(
                StartGameUseCase(linesGame, clock),
                logger,
                name: 'StartGame',
              ),
              seed: seeds.nextInt(1 << 32),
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
              startGame: LoggedUseCase(
                StartGameUseCase(mergeGame, clock),
                logger,
                name: 'StartGame',
              ),
              seed: seeds.nextInt(1 << 32),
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
      ],
      comingSoon: const ['Hexa Fit'],
    ),
  );
}
