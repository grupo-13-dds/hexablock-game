import 'package:application/i_use_case.dart';
import 'package:application/ports/i_logger.dart';
import 'package:application/ports/leaderboard.dart';
import 'package:application/ports/leaderboard_entry.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/use_cases/current_session.dart';
import 'package:application/use_cases/leaderboard_request.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/optional.dart';

import 'i_leaderboard_view.dart';
import 'leaderboard_row_view.dart';
import 'leaderboard_view_model.dart';
import 'ranked_game.dart';

/// Shows the leaderboards on the leaderboard screen: the player picks a
/// game, and for a level-based game a level, and sees each row's position,
/// username and best play, with their own row marked (API-03).
///
/// It reads through the use cases `main` gives it (AGENTS.md, rule 9): each
/// [RankedGame]'s `ReadLeaderboardUseCase`, and `ReadSessionUseCase` to
/// know who is signed in. It names no game: each game brings its own label
/// and levels. A read that throws instead of answering ends as a plain
/// message, never as a screen left busy, and is logged.
final class LeaderboardPresenter {
  /// Creates the presenter of [games], which knows the signed-in player
  /// through [readSession], shows on [view] and logs what a read throws into
  /// [logger].
  ///
  /// Throws [ArgumentError] when [games] is empty.
  LeaderboardPresenter({
    required List<RankedGame> games,
    required IUseCase<CurrentSession, Optional<String>> readSession,
    required ILeaderboardView view,
    required ILogger logger,
  }) : _games = List.unmodifiable(games),
       _readSession = readSession,
       _view = view,
       _logger = logger {
    if (games.isEmpty) {
      throw ArgumentError.value(games, 'games', 'must name a game');
    }
  }

  final List<RankedGame> _games;
  final IUseCase<CurrentSession, Optional<String>> _readSession;
  final ILeaderboardView _view;
  final ILogger _logger;

  /// The game shown, by its index in the games.
  int _game = 0;

  /// The stages of the game shown: `LevelId.none` alone for a game ranked
  /// overall, its levels otherwise.
  List<LevelId> _stages = const [LevelId.none];

  /// The ranking shown, by its index in [_stages].
  int _board = 0;

  /// The rows shown last, kept while the next read is under way.
  List<LeaderboardRowView> _rows = const [];

  /// Shows the first game's ranking; called when the screen opens.
  Future<void> open() => chooseGame(0);

  /// Shows the game at [index]: its overall ranking, or its first level's.
  Future<void> chooseGame(int index) async {
    _game = index;
    _board = 0;
    _rows = const [];
    _stages = const [LevelId.none];
    _show(busy: true, message: '');
    try {
      final levels = await _games[index].levels();
      _stages = levels.isEmpty ? const [LevelId.none] : levels;
    } catch (error) {
      _logger.log('The levels could not be read: ${error.runtimeType}');
      _show(busy: false, message: _unreadable);
      return;
    }
    await chooseBoard(0);
  }

  /// Shows the ranking at [index] of the game shown; also reads it again.
  Future<void> chooseBoard(int index) async {
    _board = index;
    _show(busy: true, message: '');
    final game = _games[_game];
    final RemoteResult<Leaderboard> result;
    final Optional<String> player;
    try {
      player = await _readSession.execute(const CurrentSession());
      result = await game.read.execute(
        LeaderboardRequest(game.gameId, levelId: _stages[index]),
      );
    } catch (error) {
      _logger.log('The ranking could not be read: ${error.runtimeType}');
      _rows = const [];
      _show(busy: false, message: _unreadable);
      return;
    }
    result.fold(
      onSuccess: (leaderboard) {
        _rows = _rowsOf(leaderboard, game, player);
        _show(busy: false, message: _rows.isEmpty ? 'No scores yet.' : '');
      },
      onFailure: (failure) {
        _rows = const [];
        _show(busy: false, message: _messageFor(failure));
      },
    );
  }

  List<LeaderboardRowView> _rowsOf(
    Leaderboard leaderboard,
    RankedGame game,
    Optional<String> player,
  ) => [
    for (final LeaderboardEntry entry in leaderboard.entries)
      LeaderboardRowView(
        position: entry.position,
        username: entry.username,
        mark: game.label.labelOf(entry.best),
        isPlayer: player.fold(
          some: (username) => username == entry.username,
          none: () => false,
        ),
      ),
  ];

  void _show({required bool busy, required String message}) => _view.show(
    LeaderboardViewModel(
      games: [for (final game in _games) game.title],
      game: _game,
      boards: _stages.length == 1 && _stages.single == LevelId.none
          ? const ['Overall']
          : [
              for (var level = 1; level <= _stages.length; level++)
                'Level $level',
            ],
      board: _board,
      rows: _rows,
      busy: busy,
      message: message,
    ),
  );

  static const _unreadable = 'The ranking could not be read. Try again later.';

  static String _messageFor(RemoteFailure failure) =>
      failure.kind == RemoteFailureKind.offline
      ? 'Cannot reach the server. Check the connection and try again.'
      : _unreadable;
}
