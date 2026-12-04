import 'dart:async';
import 'dart:convert';

import 'package:adapters/remote/backend_api.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

RemoteFailureKind _kindOf(RemoteResult<Object?> result) => result.fold(
  onSuccess: (value) => fail('expected a failure, got $value'),
  onFailure: (failure) => failure.kind,
);

void main() {
  group('BackendApi', () {
    test('should_put_the_routes_under_api_v1_when_the_base_has_a_path', () async {
      // Rule: API-06.
      // Arrange
      final asked = <Uri>[];
      final api = BackendApi(
        MockClient((request) async {
          asked.add(request.url);
          return http.Response('{}', 200);
        }),
        Uri.parse('https://example.test/hexablock'),
      );

      // Act
      await api.get(['games', 'lines', 'leaderboard'], query: {'limit': '5'});

      // Assert
      expect(
        asked.single.toString(),
        'https://example.test/hexablock/api/v1/games/lines/leaderboard?limit=5',
      );
    });

    test('should_be_offline_when_the_connection_fails', () async {
      // Rule: API-06.
      // Arrange
      final api = BackendApi(
        MockClient((_) async => throw http.ClientException('refused')),
        Uri.parse('http://backend.test'),
      );

      // Act
      final result = await api.post(['auth', 'login'], {});

      // Assert
      expect(_kindOf(result), RemoteFailureKind.offline);
    });

    test('should_be_offline_when_no_answer_comes_in_time', () async {
      // Rule: API-06.
      // Arrange
      final api = BackendApi(
        MockClient((_) => Completer<http.Response>().future),
        Uri.parse('http://backend.test'),
        timeout: const Duration(milliseconds: 10),
      );

      // Act
      final result = await api.get(['health']);

      // Assert
      expect(_kindOf(result), RemoteFailureKind.offline);
    });

    test(
      'should_be_offline_when_the_whole_call_outlasts_one_deadline',
      () async {
        // Rule: API-06.
        // Arrange
        // Each half of the call (the answer, then its body) is within the
        // deadline; together they are not.
        final api = BackendApi(
          MockClient.streaming((request, _) async {
            await Future<void>.delayed(const Duration(milliseconds: 250));
            return http.StreamedResponse(
              Stream.fromFuture(
                Future<List<int>>.delayed(
                  const Duration(milliseconds: 250),
                  () => utf8.encode('{}'),
                ),
              ),
              200,
            );
          }),
          Uri.parse('http://backend.test'),
          timeout: const Duration(milliseconds: 400),
        );

        // Act
        final result = await api.get(['health']);

        // Assert
        expect(_kindOf(result), RemoteFailureKind.offline);
      },
    );

    test('should_be_a_server_error_when_the_answer_is_not_json', () async {
      // Rule: API-06.
      // Arrange
      final api = BackendApi(
        MockClient((_) async => http.Response('<html>Bad gateway</html>', 502)),
        Uri.parse('http://backend.test'),
      );

      // Act
      final result = await api.get(['health']);

      // Assert
      expect(_kindOf(result), RemoteFailureKind.serverError);
    });

    test('should_be_a_server_error_when_the_backend_fails', () async {
      // Rule: API-06.
      // Arrange
      final api = BackendApi(
        MockClient(
          (_) async => http.Response(
            jsonEncode({'code': 'INTERNAL_ERROR', 'message': 'boom'}),
            500,
          ),
        ),
        Uri.parse('http://backend.test'),
      );

      // Act
      final result = await api.get(['health']);

      // Assert
      expect(_kindOf(result), RemoteFailureKind.serverError);
    });
  });
}
