import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

/// One request and its answer, copied from the backend's contract.
///
/// The files in `test/fixtures/api_examples/` are copies of the backend
/// repository's `docs/api-examples/*.json` (grupo-13-dds/hexablock-backend,
/// branch `feat/validate-fit-level-content`, commit 7854c4d; `06-list-levels`
/// from `main`, commit b3af4ea), which the backend's own e2e test
/// (`test/e2e/api-examples.e2e-spec.ts`) replays against the real API. Replaying the same files here is this client's
/// contract test (TST-07): if either side drifts from the examples, its own
/// suite fails. Copy them again when the backend changes them.
final class ApiExample {
  ApiExample._(this.method, this.path, this.headers, this.body, this.response);

  /// Reads `test/fixtures/api_examples/<name>.json`.
  factory ApiExample.named(String name) {
    final file = File('test/fixtures/api_examples/$name.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final request = json['request']! as Map<String, Object?>;
    final response = json['response']! as Map<String, Object?>;
    return ApiExample._(
      request['method']! as String,
      Uri.parse(request['path']! as String),
      (request['headers'] as Map<String, Object?>? ?? const {}).cast(),
      request['body'],
      response,
    );
  }

  /// The request's method.
  final String method;

  /// The request's path and query.
  final Uri path;

  /// The headers the request must carry.
  final Map<String, String> headers;

  /// The request's JSON body, if any.
  final Object? body;

  final Map<String, Object?> response;

  /// A client that answers the example's response to any request, for the
  /// examples whose request this client never sends as written (a body of
  /// the wrong type, a missing token).
  http.Client answeringClient() => MockClient((_) async => _answer());

  http.Response _answer() => http.Response(
    jsonEncode(response['body']),
    response['status']! as int,
    headers: {'content-type': 'application/json'},
  );

  /// A client that checks every request against this example and answers
  /// the example's response.
  http.Client client() => MockClient((request) async {
    expect(request.method, method);
    expect(request.url.path, path.path);
    for (final MapEntry(:key, :value) in path.queryParameters.entries) {
      expect(request.url.queryParameters[key], value);
    }
    for (final MapEntry(:key, :value) in headers.entries) {
      expect(request.headers[key], value);
    }
    if (body != null) expect(jsonDecode(request.body), body);
    return _answer();
  });
}
