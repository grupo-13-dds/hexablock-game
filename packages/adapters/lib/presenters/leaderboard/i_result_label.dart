import 'package:domain/engine/game_result.dart';

/// Writes one game's best play as the leaderboard shows it: points, or
/// stars and time.
///
/// Strategy pattern: the strategy. `main` gives each game on the
/// leaderboard its own label, as it gives each game's gateway its own
/// `IMarkMapper`, so the leaderboard presenter never asks which game it
/// shows (AGENTS.md, rule 2).
abstract interface class IResultLabel {
  /// The text of [best], for example "900 points".
  String labelOf(GameResult best);
}
