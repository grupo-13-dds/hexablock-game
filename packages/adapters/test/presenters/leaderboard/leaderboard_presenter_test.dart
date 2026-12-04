import 'package:adapters/presenters/leaderboard/high_score_result_label.dart';
import 'package:adapters/presenters/leaderboard/i_leaderboard_view.dart';
import 'package:adapters/presenters/leaderboard/leaderboard_presenter.dart';
import 'package:adapters/presenters/leaderboard/leaderboard_view_model.dart';
import 'package:adapters/presenters/leaderboard/level_stars_result_label.dart';
import 'package:adapters/presenters/leaderboard/ranked_game.dart';
import 'package:application/i_use_case.dart';
import 'package:application/ports/i_logger.dart';
import 'package:application/ports/leaderboard.dart';
import 'package:application/ports/leaderboard_entry.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/use_cases/current_session.dart';
import 'package:application/use_cases/leaderboard_request.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/optional.dart';
import 'package:test/test.dart';

/// A logger that keeps every message, for a test to read.
final class _FakeLogger implements ILogger {
  final List<String> messages = [];

  @override
  void log(String message) => messages.add(message);
}

/// Keeps every view model the presenter shows.
final class _FakeView implements ILeaderboardView {
  final List<LeaderboardViewModel> shown = [];

  @override
  void show(LeaderboardViewModel viewModel) => shown.add(viewModel);
}

/// A leaderboard reader that answers [_answer] for every request and keeps
/// the requests.
final class _FakeRead
    implements IUseCase<LeaderboardRequest, RemoteResult<Leaderboard>> {
  _FakeRead(this._answer);

  final RemoteResult<Leaderboard> Function(LeaderboardRequest request) _answer;
  final List<LeaderboardRequest> requests = [];

  @override
  Future<RemoteResult<Leaderboard>> execute(LeaderboardRequest input) async {
    requests.add(input);
    return _answer(input);
  }
}

/// A leaderboard reader that fails with an error, as a bug would.
final class _FakeFailingRead
    implements IUseCase<LeaderboardRequest, RemoteResult<Leaderboard>> {
  const _FakeFailingRead();

  @override
  Future<RemoteResult<Leaderboard>> execute(LeaderboardRequest input) async =>
      throw StateError('unexpected');
}

/// A session that names [_player].
final class _FakeSession implements IUseCase<CurrentSession, Optional<String>> {
  const _FakeSession(this._player);

  final Optional<String> _player;

  @override
  Future<Optional<String>> execute(CurrentSession input) async => _player;
}

/// Ana first with [first], Ben second with [second], on [request]'s board.
RemoteResult<Leaderboard> _anaAndBen(
  LeaderboardRequest request,
  GameResult first,
  GameResult second,
) => RemoteResult.success(
  Leaderboard(
    gameId: request.gameId,
    levelId: request.levelId,
    entries: [
      LeaderboardEntry(
        position: 1,
        username: 'ana',
        best: first,
        achievedAt: DateTime.utc(2026, 11, 20),
      ),
      LeaderboardEntry(
        position: 2,
        username: 'ben',
        best: second,
        achievedAt: DateTime.utc(2026, 11, 20),
      ),
    ],
  ),
);

_FakeRead _linesRead() => _FakeRead(
  (request) => _anaAndBen(
    request,
    const GameResult(900, false, Duration(minutes: 3)),
    const GameResult(700, false, Duration(minutes: 2)),
  ),
);

RankedGame _linesGame(
  IUseCase<LeaderboardRequest, RemoteResult<Leaderboard>> read,
) => RankedGame(
  title: 'Hexa Lines',
  gameId: const GameId('lines'),
  read: read,
  label: const HighScoreResultLabel(),
);

RankedGame _fitGame(_FakeRead read) => RankedGame(
  title: 'Hexa Fit',
  gameId: const GameId('fit'),
  read: read,
  label: const LevelStarsResultLabel(),
  levels: () async => [LevelId('fit-1'), LevelId('fit-2')],
);

_FakeRead _fitRead() => _FakeRead(
  (request) => _anaAndBen(
    request,
    const GameResult(3, true, Duration(seconds: 40)),
    const GameResult(2, true, Duration(seconds: 55)),
  ),
);

void main() {
  group('LeaderboardPresenter', () {
    test('should_show_each_row_when_the_first_game_opens', () async {
      // Rule: API-03.
      // Arrange
      final view = _FakeView();
      final presenter = LeaderboardPresenter(
        games: [_linesGame(_linesRead())],
        readSession: const _FakeSession(Optional.none()),
        view: view,
        logger: _FakeLogger(),
      );

      // Act
      await presenter.open();

      // Assert
      expect(
        [
          for (final row in view.shown.last.rows)
            '${row.position} ${row.username} ${row.mark}',
        ],
        ['1 ana 900 points', '2 ben 700 points'],
      );
    });

    test('should_read_the_overall_board_when_the_game_has_no_levels', () async {
      // Rule: API-03.
      // Arrange
      final read = _linesRead();
      final view = _FakeView();
      final presenter = LeaderboardPresenter(
        games: [_linesGame(read)],
        readSession: const _FakeSession(Optional.none()),
        view: view,
        logger: _FakeLogger(),
      );

      // Act
      await presenter.open();

      // Assert
      expect(read.requests.single.levelId, LevelId.none);
      expect(view.shown.last.boards, ['Overall']);
    });

    test('should_offer_one_board_per_level_when_the_game_has_levels', () async {
      // Rule: API-03.
      // Arrange
      final view = _FakeView();
      final presenter = LeaderboardPresenter(
        games: [_linesGame(_linesRead()), _fitGame(_fitRead())],
        readSession: const _FakeSession(Optional.none()),
        view: view,
        logger: _FakeLogger(),
      );

      // Act
      await presenter.chooseGame(1);

      // Assert
      expect(view.shown.last.boards, ['Level 1', 'Level 2']);
      expect(view.shown.last.rows.first.mark, '3 stars, 0:40');
    });

    test('should_read_that_level_when_a_level_is_chosen', () async {
      // Rule: API-03.
      // Arrange
      final read = _fitRead();
      final presenter = LeaderboardPresenter(
        games: [_fitGame(read)],
        readSession: const _FakeSession(Optional.none()),
        view: _FakeView(),
        logger: _FakeLogger(),
      );
      await presenter.open();

      // Act
      await presenter.chooseBoard(1);

      // Assert
      expect(read.requests.last.levelId, LevelId('fit-2'));
    });

    test('should_mark_the_players_row_when_they_are_signed_in', () async {
      // Rule: API-03.
      // Arrange
      final view = _FakeView();
      final presenter = LeaderboardPresenter(
        games: [_linesGame(_linesRead())],
        readSession: const _FakeSession(Optional.of('ben')),
        view: view,
        logger: _FakeLogger(),
      );

      // Act
      await presenter.open();

      // Assert
      expect(
        [for (final row in view.shown.last.rows) row.isPlayer],
        [false, true],
      );
    });

    test('should_say_there_are_no_scores_when_the_board_is_empty', () async {
      // Rule: API-03.
      // Arrange
      final view = _FakeView();
      final presenter = LeaderboardPresenter(
        games: [
          _linesGame(
            _FakeRead(
              (request) => RemoteResult.success(
                Leaderboard(
                  gameId: request.gameId,
                  levelId: request.levelId,
                  entries: const [],
                ),
              ),
            ),
          ),
        ],
        readSession: const _FakeSession(Optional.none()),
        view: view,
        logger: _FakeLogger(),
      );

      // Act
      await presenter.open();

      // Assert
      expect(view.shown.last.message, 'No scores yet.');
    });

    test('should_say_the_server_is_unreachable_when_offline', () async {
      // Rule: API-03.
      // Arrange
      final view = _FakeView();
      final presenter = LeaderboardPresenter(
        games: [
          _linesGame(
            _FakeRead(
              (_) => RemoteResult.failure(
                const RemoteFailure(
                  RemoteFailureKind.offline,
                  code: 'NETWORK_UNREACHABLE',
                  message: 'no connection',
                ),
              ),
            ),
          ),
        ],
        readSession: const _FakeSession(Optional.none()),
        view: view,
        logger: _FakeLogger(),
      );

      // Act
      await presenter.open();

      // Assert
      expect(
        view.shown.last.message,
        'Cannot reach the server. Check the connection and try again.',
      );
    });
  });

  group('LeaderboardPresenter failures', () {
    test('should_stop_being_busy_when_the_read_throws', () async {
      // Rule: API-03.
      // Arrange
      final view = _FakeView();
      final presenter = LeaderboardPresenter(
        games: [_linesGame(const _FakeFailingRead())],
        readSession: const _FakeSession(Optional.none()),
        view: view,
        logger: _FakeLogger(),
      );

      // Act
      await presenter.open();

      // Assert
      expect(view.shown.last.busy, isFalse);
      expect(
        view.shown.last.message,
        'The ranking could not be read. Try again later.',
      );
    });

    test('should_stop_being_busy_when_listing_the_levels_throws', () async {
      // Rule: API-03.
      // Arrange
      final view = _FakeView();
      final presenter = LeaderboardPresenter(
        games: [
          RankedGame(
            title: 'Hexa Fit',
            gameId: const GameId('fit'),
            read: _fitRead(),
            label: const LevelStarsResultLabel(),
            levels: () async => throw StateError('unexpected'),
          ),
        ],
        readSession: const _FakeSession(Optional.none()),
        view: view,
        logger: _FakeLogger(),
      );

      // Act
      await presenter.chooseGame(0);

      // Assert
      expect(view.shown.last.busy, isFalse);
      expect(
        view.shown.last.message,
        'The ranking could not be read. Try again later.',
      );
    });
  });

  group('LeaderboardPresenter logging', () {
    test('should_log_the_failure_when_the_read_throws', () async {
      // Rule: API-03.
      // Arrange
      final logger = _FakeLogger();
      final presenter = LeaderboardPresenter(
        games: [_linesGame(const _FakeFailingRead())],
        readSession: const _FakeSession(Optional.none()),
        view: _FakeView(),
        logger: logger,
      );

      // Act
      await presenter.open();

      // Assert
      expect(logger.messages.single, contains('StateError'));
      expect(logger.messages.single, isNot(contains('unexpected')));
    });

    test('should_log_the_failure_when_listing_the_levels_throws', () async {
      // Rule: API-03.
      // Arrange
      final logger = _FakeLogger();
      final presenter = LeaderboardPresenter(
        games: [
          RankedGame(
            title: 'Hexa Fit',
            gameId: const GameId('fit'),
            read: _fitRead(),
            label: const LevelStarsResultLabel(),
            levels: () async => throw StateError('no catalog'),
          ),
        ],
        readSession: const _FakeSession(Optional.none()),
        view: _FakeView(),
        logger: logger,
      );

      // Act
      await presenter.chooseGame(0);

      // Assert
      expect(logger.messages.single, contains('StateError'));
      expect(logger.messages.single, isNot(contains('no catalog')));
    });
  });

  group('LevelStarsResultLabel', () {
    test('should_write_one_star_in_the_singular_when_one_is_earned', () {
      // Rule: FIT-14.
      // Arrange
      const label = LevelStarsResultLabel();

      // Act
      final text = label.labelOf(
        const GameResult(1, true, Duration(minutes: 1, seconds: 5)),
      );

      // Assert
      expect(text, '1 star, 1:05');
    });

    test(
      'should_write_no_time_below_zero_when_the_elapsed_time_is_negative',
      () {
        // Rule: FIT-14.
        // Arrange
        const label = LevelStarsResultLabel();

        // Act
        final text = label.labelOf(
          const GameResult(2, true, Duration(seconds: -5)),
        );

        // Assert
        expect(text, '2 stars, 0:00');
      },
    );
  });
}
