// Runs the real HTTP gateways against a backend running on this computer.
// Skipped unless HEXA_LIVE_API is set, so CI skips it. To run it:
//   $env:HEXA_LIVE_API='1'; dart test test/remote/live_backend_test.dart
import 'dart:io';

import 'package:adapters/mappers/high_score_mark_mapper.dart';
import 'package:adapters/remote/backend_api.dart';
import 'package:adapters/remote/http_auth_gateway.dart';
import 'package:adapters/remote/http_leaderboard_reader.dart';
import 'package:adapters/remote/http_progress_sync_gateway.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:test/test.dart';

final _baseUrl = Uri.parse(
  Platform.environment['HEXA_API_BASE_URL'] ?? 'http://localhost:3000',
);

TValue _valueOf<TValue>(RemoteResult<TValue> result) => result.fold(
  onSuccess: (value) => value,
  onFailure: (failure) =>
      fail('${failure.kind} ${failure.code}: ${failure.message}'),
);

RemoteFailure _failureOf<TValue>(RemoteResult<TValue> result) => result.fold(
  onSuccess: (value) => fail('Expected a failure, got $value'),
  onFailure: (failure) => failure,
);

void main() {
  final api = BackendApi.connectedTo(_baseUrl);
  final auth = HttpAuthGateway(api);
  const mapper = HighScoreMarkMapper();
  final sync = HttpProgressSyncGateway(api, mapper);
  final leaderboard = HttpLeaderboardReader(api, mapper);
  const lines = GameId('lines');

  final stamp = DateTime.now().millisecondsSinceEpoch;
  final email = 'live-$stamp@example.com';
  final username = 'live$stamp'.substring(0, 16);
  const password = 'secret-123';
  late SignedInPlayer player;

  group(
    'live backend at $_baseUrl',
    skip: Platform.environment['HEXA_LIVE_API'] == null
        ? 'Set HEXA_LIVE_API=1 with the backend running'
        : null,
    () {
      test('should_answer_a_session_when_registering_a_new_player', () async {
        player = _valueOf(
          await auth.register(
            email: email,
            username: username,
            password: password,
          ),
        );
        expect(player.username, username);
        expect(player.token.value, isNotEmpty);
      });

      test('should_sign_in_the_same_player_when_logging_in', () async {
        final again = _valueOf(
          await auth.login(email: email, password: password),
        );
        expect(again.playerId, player.playerId);
        player = again;
      });

      test('should_refuse_when_the_password_is_wrong', () async {
        final failure = _failureOf(
          await auth.login(email: email, password: 'wrong-password'),
        );
        expect(
          failure.kind,
          anyOf(RemoteFailureKind.unauthenticated, RemoteFailureKind.rejected),
        );
        print('wrong password -> ${failure.kind} ${failure.code}');
      });

      test('should_keep_the_best_mark_when_syncing_two', () async {
        final bests = _valueOf(
          await sync.sync(lines, const [
            GameResult(700, false, Duration(seconds: 60)),
            GameResult(900, false, Duration(seconds: 90)),
          ], player.token),
        );
        expect(bests.map((best) => best.score), [900]);
      });

      test('should_list_the_new_player_when_reading_the_ranking', () async {
        final board = _valueOf(
          await leaderboard.read(lines, LevelId.none, 100),
        );
        print('lines leaderboard: ${board.entries.length} rows');
        expect(
          board.entries.where((entry) => entry.username == username),
          hasLength(1),
        );
      });
    },
  );
}
