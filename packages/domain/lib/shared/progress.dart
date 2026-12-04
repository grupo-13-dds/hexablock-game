import '../engine/game_result.dart';
import '../engine/level_id.dart';
import 'i_progress_model.dart';

/// What is kept for a game between plays: the best play of each stage
/// (APP-09).
///
/// A stage is a level (Fit) or no level at all (`LevelId.none`, for Lines
/// and Merge, whose one best is the high score). Every game fills this same
/// shape, the `GameResult` its matches announce, so no game carries a field
/// it never uses, and a new game keeps its progress here without an edit.
/// What counts as the best is each game's own rule, its `IProgressModel`.
///
/// Immutable: recording a play returns a new [Progress].
final class Progress {
  /// Creates a progress holding [bests], the best play of each stage;
  /// [bests] is copied.
  Progress({Map<LevelId, GameResult> bests = const {}})
    : bests = Map.unmodifiable(bests);

  /// The best play of each stage played so far.
  final Map<LevelId, GameResult> bests;

  /// The best score of [stage]: points for Lines and Merge, stars for Fit;
  /// 0 when the stage was never played.
  int scoreFor(LevelId stage) => _bestFor(stage).score;

  /// The progress after [result]: [result] becomes the best of its stage
  /// when [model] ranks it above the stage's best, and nothing changes
  /// otherwise (this same progress is given back).
  Progress record(GameResult result, IProgressModel model) {
    final stage = result.levelId;
    if (!model.beats(result, _bestFor(stage))) return this;
    return Progress(bests: {...bests, stage: result});
  }

  /// The best play of [stage]. A stage never played counts as a play that
  /// scored 0 in no time (Special Case): any play with a score beats it, and
  /// a play that scored nothing never does.
  GameResult _bestFor(LevelId stage) =>
      bests[stage] ?? GameResult(0, false, Duration.zero, levelId: stage);

  /// A short line for the log: how many stages hold a best, such as
  /// `3 bests`.
  @override
  String toString() => '${bests.length} bests';
}
