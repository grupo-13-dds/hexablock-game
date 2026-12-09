import 'dart:convert';

import 'package:adapters/mappers/fit_level_json_mapper.dart';
import 'package:adapters/mappers/high_score_mark_mapper.dart';
import 'package:adapters/mappers/level_stars_mark_mapper.dart';
import 'package:adapters/remote/backend_api.dart';
import 'package:adapters/remote/http_auth_gateway.dart';
import 'package:adapters/remote/http_level_gateway.dart';
import 'package:adapters/remote/http_leaderboard_reader.dart';
import 'package:adapters/remote/http_progress_sync_gateway.dart';
import 'package:application/ports/access_token.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_result.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/shared/game_id.dart';
import 'package:test/test.dart';

import 'api_example.dart';

// Contract tests (TST-07): each test replays one of the backend's own
// examples, copied into test/fixtures/api_examples/ (see ApiExample).

final _base = Uri.parse('http://backend.test');
final _token = AccessToken('token-for-player-1', DateTime.utc(2026, 11, 21));

BackendApi _api(ApiExample example) => BackendApi(example.client(), _base);

RemoteFailure _failureOf<TValue>(RemoteResult<TValue> result) => result.fold(
  onSuccess: (value) => fail('expected a failure, got $value'),
  onFailure: (failure) => failure,
);

TValue _valueOf<TValue>(RemoteResult<TValue> result) => result.fold(
  onSuccess: (value) => value,
  onFailure: (failure) => fail('expected a value, got $failure'),
);

void main() {
  group('HttpAuthGateway against the backend examples', () {
    test(
      'should_sign_in_the_new_player_when_registering_as_example_01',
      () async {
        // Rule: API-01.
        // Arrange
        final example = ApiExample.named('01-register');
        final gateway = HttpAuthGateway(_api(example));

        // Act
        final result = await gateway.register(
          email: 'ana@example.com',
          username: 'ana',
          password: 'secret-123',
        );

        // Assert
        final player = _valueOf(result);
        expect(player.playerId, 'player-1');
        expect(player.username, 'ana');
        expect(
          player.token,
          AccessToken('token-for-player-1', DateTime.utc(2026, 11, 21, 13)),
        );
      },
    );

    test('should_sign_in_the_player_when_logging_in_as_example_02', () async {
      // Rule: API-01.
      // Arrange
      final example = ApiExample.named('02-login');
      final gateway = HttpAuthGateway(_api(example));

      // Act
      final result = await gateway.login(
        email: 'ana@example.com',
        password: 'secret-123',
      );

      // Assert
      expect(_valueOf(result).token.value, 'token-for-player-1');
    });

    test(
      'should_be_rejected_with_the_backend_code_when_the_email_is_taken',
      () async {
        // Rule: API-01.
        // Arrange
        final example = ApiExample.named('13-error-conflict');
        final gateway = HttpAuthGateway(_api(example));

        // Act
        final result = await gateway.register(
          email: 'ana@example.com',
          username: 'ana2',
          password: 'secret-123',
        );

        // Assert
        final failure = _failureOf(result);
        expect(failure.kind.name, 'rejected');
        expect(failure.code, 'EMAIL_ALREADY_REGISTERED');
      },
    );

    test('should_be_rejected_when_the_backend_refuses_the_input', () async {
      // Rule: API-01.
      // Arrange: example 09 sends a number as the email, which this client
      // cannot, so only its answer is replayed.
      final example = ApiExample.named('09-error-validation');
      final gateway = HttpAuthGateway(
        BackendApi(example.answeringClient(), _base),
      );

      // Act
      final result = await gateway.register(
        email: 'not-an-email',
        username: 'ana',
        password: 'secret-123',
      );

      // Assert
      expect(_failureOf(result).code, 'INVALID_INPUT');
    });
  });

  group('HttpProgressSyncGateway against the backend examples', () {
    test(
      'should_read_the_kept_best_when_syncing_the_lines_marks_of_example_03',
      () async {
        // Rule: LIN-12.
        // Arrange
        final example = ApiExample.named('03-sync-progress');
        final gateway = HttpProgressSyncGateway(
          _api(example),
          const HighScoreMarkMapper(),
        );

        // Act
        final result = await gateway.sync(const GameId('lines'), const [
          GameResult(700, false, Duration.zero),
          GameResult(900, false, Duration.zero),
        ], _token);

        // Assert
        final best = _valueOf(result).single;
        expect(best.score, 900);
        expect(best.levelId, LevelId.none);
      },
    );

    test('should_read_the_saved_bests_when_there_is_nothing_to_send', () async {
      // Rule: API-02.
      // Arrange
      final example = ApiExample.named('04-get-progress');
      final gateway = HttpProgressSyncGateway(
        _api(example),
        const HighScoreMarkMapper(),
      );

      // Act
      final result = await gateway.sync(
        const GameId('lines'),
        const [],
        _token,
      );

      // Assert
      expect(_valueOf(result).single.score, 900);
    });

    test(
      'should_be_unauthenticated_when_the_backend_needs_a_session',
      () async {
        // Rule: API-06.
        // Arrange: example 10 sends no token, which this gateway never does,
        // so only its answer is replayed.
        final example = ApiExample.named('10-error-unauthenticated');
        final gateway = HttpProgressSyncGateway(
          BackendApi(example.answeringClient(), _base),
          const HighScoreMarkMapper(),
        );

        // Act
        final result = await gateway.sync(
          const GameId('lines'),
          const [],
          _token,
        );

        // Assert
        final failure = _failureOf(result);
        expect(failure.kind.name, 'unauthenticated');
        expect(failure.code, 'NOT_AUTHENTICATED');
      },
    );
  });

  group('HttpLeaderboardReader against the backend examples', () {
    test('should_read_the_overall_rows_when_asking_as_example_07', () async {
      // Rule: API-03.
      // Arrange
      final example = ApiExample.named('07-leaderboard');
      final reader = HttpLeaderboardReader(
        _api(example),
        const HighScoreMarkMapper(),
      );

      // Act
      final result = await reader.read(const GameId('lines'), LevelId.none, 2);

      // Assert
      final rows = _valueOf(result).entries;
      expect(rows.map((row) => row.username), ['ana', 'ben']);
      expect(rows.map((row) => row.best.score), [900, 700]);
      expect(rows.first.position, 1);
    });

    test(
      'should_read_stars_and_time_when_reading_the_level_board_of_example_08',
      () async {
        // Rule: FIT-14.
        // Arrange
        final example = ApiExample.named('08-level-leaderboard');
        final reader = HttpLeaderboardReader(
          _api(example),
          const LevelStarsMarkMapper(),
        );

        // Act
        final result = await reader.read(
          const GameId('fit'),
          LevelId('fit-1'),
          20,
        );

        // Assert
        final first = _valueOf(result).entries.first;
        expect(first.best.score, 3);
        expect(first.best.elapsed, const Duration(seconds: 40));
        expect(first.best.levelId, LevelId('fit-1'));
      },
    );
  });

  group('HttpLevelGateway against the backend examples', () {
    test(
      'should_give_the_levels_and_their_revision_when_reading_example_06',
      () async {
        // Rule: FIT-18.
        // Arrange
        final example = ApiExample.named('06-list-levels');
        final gateway = HttpLevelGateway(
          BackendApi(example.answeringClient(), _base),
          const GameId('fit'),
          const FitLevelJsonMapper(HexGeometry()),
        );

        // Act
        final file = _valueOf(await gateway.latest());

        // Assert
        expect(file.revision, 1);
        expect(
          jsonDecode(file.records),
          (example.response['body']! as Map<String, Object?>)['levels'],
        );
      },
    );
  });
}
