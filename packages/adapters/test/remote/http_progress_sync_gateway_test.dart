import 'dart:convert';

import 'package:adapters/mappers/level_stars_mark_mapper.dart';
import 'package:adapters/remote/backend_api.dart';
import 'package:adapters/remote/http_progress_sync_gateway.dart';
import 'package:application/ports/access_token.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

final _token = AccessToken('token', DateTime.utc(2026, 12));

GameResult _level(int number) => GameResult(
  3,
  true,
  const Duration(seconds: 30),
  levelId: LevelId('fit-$number'),
);

void main() {
  group('HttpProgressSyncGateway', () {
    test(
      'should_send_at_most_100_marks_per_call_when_there_are_more',
      () async {
        // Rule: API-02.
        // Arrange
        final batches = <int>[];
        final api = BackendApi(
          MockClient((request) async {
            final marks = (jsonDecode(request.body) as Map)['marks'] as List;
            batches.add(marks.length);
            return http.Response(jsonEncode({'bests': <Object>[]}), 200);
          }),
          Uri.parse('http://backend.test'),
        );
        final gateway = HttpProgressSyncGateway(
          api,
          const LevelStarsMarkMapper(),
        );

        // Act
        await gateway.sync(const GameId('fit'), [
          for (var level = 1; level <= 150; level++) _level(level),
        ], _token);

        // Assert
        expect(batches, [100, 50]);
      },
    );

    test(
      'should_send_the_other_bests_when_a_saved_fit_best_has_no_level',
      () async {
        // Rule: FIT-14.
        // Arrange: an older build kept a Fit best with no level.
        final sent = <Object?>[];
        final api = BackendApi(
          MockClient((request) async {
            sent.addAll((jsonDecode(request.body) as Map)['marks'] as List);
            return http.Response(jsonEncode({'bests': <Object>[]}), 200);
          }),
          Uri.parse('http://backend.test'),
        );
        final gateway = HttpProgressSyncGateway(
          api,
          const LevelStarsMarkMapper(),
        );

        // Act
        final answer = await gateway.sync(const GameId('fit'), [
          const GameResult(2, true, Duration(seconds: 9)),
          _level(1),
        ], _token);

        // Assert
        expect(answer.succeeded, isTrue);
        expect(sent, [
          {
            'levelId': 'fit-1',
            'metrics': {'stars': 3, 'elapsedMs': 30000},
          },
        ]);
      },
    );

    test(
      'should_leave_out_a_best_it_cannot_read_when_the_others_are_fine',
      () async {
        // Rule: FIT-14.
        // Arrange: the second best has no time, as an older client sent it.
        final api = BackendApi(
          MockClient(
            (_) async => http.Response(
              jsonEncode({
                'bests': [
                  {
                    'levelId': 'fit-1',
                    'metrics': {'stars': 3, 'elapsedMs': 30000},
                    'achievedAt': '2026-11-20T18:00:00.000Z',
                  },
                  {
                    'levelId': 'fit-2',
                    'metrics': {'stars': 2},
                    'achievedAt': '2026-11-20T18:00:00.000Z',
                  },
                ],
              }),
              200,
            ),
          ),
          Uri.parse('http://backend.test'),
        );
        final gateway = HttpProgressSyncGateway(
          api,
          const LevelStarsMarkMapper(),
        );

        // Act
        final result = await gateway.sync(const GameId('fit'), [
          _level(1),
        ], _token);

        // Assert
        expect(
          result.fold(
            onSuccess: (bests) =>
                bests.map((best) => best.levelId.value).toList(),
            onFailure: (failure) => fail('$failure'),
          ),
          ['fit-1'],
        );
      },
    );

    test('should_fail_and_stop_when_a_batch_fails_partway', () async {
      // Rule: API-02, API-06.
      // Arrange: 250 bests, so three calls; the second one fails.
      var calls = 0;
      final api = BackendApi(
        MockClient((request) async {
          calls++;
          if (calls == 2) return http.Response('{}', 503);
          return http.Response(jsonEncode({'bests': <Object>[]}), 200);
        }),
        Uri.parse('http://backend.test'),
      );
      final gateway = HttpProgressSyncGateway(
        api,
        const LevelStarsMarkMapper(),
      );

      // Act
      final result = await gateway.sync(const GameId('fit'), [
        for (var level = 1; level <= 250; level++) _level(level),
      ], _token);

      // Assert: the failure is given back and the third call never goes out.
      expect(result.succeeded, isFalse);
      expect(calls, 2);
    });
  });
}
