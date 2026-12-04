import 'dart:convert';

import 'package:adapters/mappers/high_score_mark_mapper.dart';
import 'package:adapters/remote/backend_api.dart';
import 'package:adapters/remote/http_auth_gateway.dart';
import 'package:adapters/remote/http_leaderboard_reader.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

BackendApi _answering(Object body) => BackendApi(
  MockClient((_) async => http.Response(jsonEncode(body), 200)),
  Uri.parse('http://backend.test'),
);

RemoteFailure _failureOf<TValue>(RemoteResult<TValue> result) => result.fold(
  onSuccess: (value) => fail('expected a failure, got $value'),
  onFailure: (failure) => failure,
);

void main() {
  group('HttpAuthGateway', () {
    test(
      'should_fail_when_the_backend_answers_something_that_is_no_session',
      () async {
        // Rule: API-06.
        // Arrange
        final gateway = HttpAuthGateway(_answering({'welcome': 'ana'}));

        // Act
        final result = await gateway.login(
          email: 'ana@example.com',
          password: 'secret-123',
        );

        // Assert
        expect(_failureOf(result).code, 'UNREADABLE_RESPONSE');
      },
    );

    test('should_fail_when_the_session_has_an_empty_token', () async {
      // Rule: API-06.
      // Arrange
      final gateway = HttpAuthGateway(
        _answering({
          'accessToken': ' ',
          'expiresAt': '2026-12-04T00:00:00.000Z',
          'player': {'id': 'player-1', 'username': 'ana'},
        }),
      );

      // Act
      final result = await gateway.login(
        email: 'ana@example.com',
        password: 'secret-123',
      );

      // Assert
      expect(_failureOf(result).code, 'UNREADABLE_RESPONSE');
    });
  });

  group('HttpLeaderboardReader', () {
    test(
      'should_fail_when_the_backend_answers_something_that_is_no_board',
      () async {
        // Rule: API-06.
        // Arrange
        final reader = HttpLeaderboardReader(
          _answering({'entries': 'none'}),
          const HighScoreMarkMapper(),
        );

        // Act
        final result = await reader.read(
          const GameId('lines'),
          LevelId.none,
          20,
        );

        // Assert
        expect(_failureOf(result).code, 'UNREADABLE_RESPONSE');
      },
    );
  });
}
