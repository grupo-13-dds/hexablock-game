import '../engine/game_result.dart';

/// Decides, for one game, whether a finished play is better than the best
/// play kept so far for the same stage.
///
/// Strategy pattern: the strategy. Every game keeps its progress the same
/// way, the best play of each stage (`Progress`), and the games differ only
/// in what "better" means: a higher score for Lines and Merge (LIN-12,
/// MRG-12), more stars and then less time for Fit (FIT-14). The code that
/// saves progress never knows which rule it holds.
abstract interface class IProgressModel {
  /// Whether [candidate] beats [best], two plays of the same stage.
  bool beats(GameResult candidate, GameResult best);
}
