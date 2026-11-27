import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';

import 'leaderboard_entry.dart';

/// The top players of one game, overall ([levelId] is `LevelId.none`) or in
/// one level, best first.
///
/// Value Object: immutable; [entries] is copied.
final class Leaderboard {
  /// Creates the leaderboard of [gameId] and [levelId] with [entries].
  Leaderboard({
    required this.gameId,
    required this.levelId,
    required List<LeaderboardEntry> entries,
  }) : entries = List.unmodifiable(entries);

  /// The game ranked.
  final GameId gameId;

  /// The level ranked; `LevelId.none` for the whole game.
  final LevelId levelId;

  /// The rows, from the first position down.
  final List<LeaderboardEntry> entries;
}
