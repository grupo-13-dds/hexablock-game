/// HexaBlock Suite's application layer: the use cases, the ports they
/// declare, and their inputs and outputs.
///
/// The outer layers import only this library. It leaves out the parts behind
/// a `GameSession` (`SessionParts`, `openSession`, `partsOf`, `snapshotOf`),
/// so a view model can read a match but act on it only through a use case
/// (UC-3).
library;

export 'src/aspects/logging_use_case_decorator.dart';
export 'src/i_use_case.dart';
export 'src/leaderboard/sync_leaderboard_request.dart';
export 'src/leaderboard/sync_response.dart';
export 'src/ports/i_leaderboard_gateway.dart';
export 'src/ports/i_logger.dart';
export 'src/ports/i_progress_repository.dart';
export 'src/ports/i_variant_factory_provider.dart';
export 'src/progress/progress_response.dart';
export 'src/session/apply_move_request.dart';
export 'src/session/game_session.dart' show GameSession;
export 'src/session/move_response.dart' show MoveResponse;
export 'src/session/session_request.dart';
export 'src/session/start_game_request.dart';
export 'src/use_cases/apply_move_use_case.dart';
export 'src/use_cases/get_progress_use_case.dart';
export 'src/use_cases/pause_game_use_case.dart';
export 'src/use_cases/redo_move_use_case.dart';
export 'src/use_cases/resume_game_use_case.dart';
export 'src/use_cases/save_progress_use_case.dart';
export 'src/use_cases/start_game_use_case.dart';
export 'src/use_cases/sync_leaderboard_use_case.dart';
export 'src/use_cases/undo_move_use_case.dart';
