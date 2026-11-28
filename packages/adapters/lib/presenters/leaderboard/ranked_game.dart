import 'package:application/i_use_case.dart';
import 'package:application/ports/leaderboard.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/use_cases/leaderboard_request.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';

import 'i_result_label.dart';

/// One game the leaderboard screen can show: its title, its id, the use
/// case that reads its rankings, how its plays are written, and its levels.
///
/// `main` builds one per game, as it builds one `GameEntry` per game for
/// the menu, so the leaderboard presenter names no game. A game without
/// levels (Lines, Merge) has one overall ranking; a level-based game (Fit)
/// has one per level, in the level order [levels] gives. Immutable.
final class RankedGame {
  /// Creates the game titled [title], with id [gameId], read through
  /// [read], whose plays [label] writes and whose levels [levels] lists.
  const RankedGame({
    required this.title,
    required this.gameId,
    required this.read,
    required this.label,
    this.levels = _noLevels,
  });

  /// The game's name, as the menu shows it.
  final String title;

  /// The game ranked.
  final GameId gameId;

  /// Reads one of the game's rankings.
  final IUseCase<LeaderboardRequest, RemoteResult<Leaderboard>> read;

  /// Writes a play of the game.
  final IResultLabel label;

  /// Lists the game's levels, in the level order; none for a game ranked
  /// only overall.
  final Future<List<LevelId>> Function() levels;

  static Future<List<LevelId>> _noLevels() async => const [];
}
