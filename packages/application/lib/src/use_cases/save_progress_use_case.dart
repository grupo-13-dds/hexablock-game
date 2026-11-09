import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/shared/game_result.dart';
import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import '../ports/i_progress_repository.dart';
import '../progress/progress_response.dart';
import '../session/game_session.dart';
import '../session/session_request.dart';

/// Records a finished match in the saved progress of its game.
///
/// It builds a [GameResult] from generic data only (score, won, time, level);
/// the variant's `IProgressModel` (Strategy) decides what that result means,
/// such as a new high score or the best stars of a level. So no rule of any
/// variant lives here.
final class SaveProgressUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IUseCase<SessionRequest<TCell, TMove, TState>, ProgressResponse> {
  /// Creates the use case over the [progress] repository.
  const SaveProgressUseCase(this._progress);

  final IProgressRepository _progress;

  /// Throws [StateError] when the match has not ended: only a finished play
  /// is a result.
  @override
  Future<ProgressResponse> execute(
    SessionRequest<TCell, TMove, TState> input,
  ) async {
    final session = input.session;
    final outcome = session.outcome;
    if (outcome == Outcome.playing) {
      throw StateError('The match of ${session.gameId.value} has not ended.');
    }
    final result = GameResult(
      session.score,
      outcome == Outcome.won,
      session.elapsed,
      levelId: session.levelId,
    );
    final saved = await _progress.load(session.gameId);
    final next = partsOf(session).progressModel.record(saved, result);
    final improved = _differs(saved, next);
    if (improved) await _progress.save(session.gameId, next);
    return ProgressResponse(next, improved: improved);
  }

  static bool _differs(Progress a, Progress b) {
    if (a.highScore != b.highScore) return true;
    if (a.starsByLevel.length != b.starsByLevel.length) return true;
    for (final MapEntry(:key, :value) in a.starsByLevel.entries) {
      if (b.starsByLevel[key] != value) return true;
    }
    return false;
  }
}
