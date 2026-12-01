import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:application/ports/access_token.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:http/http.dart' as http;

/// The HexaBlock backend's REST API as the gateways see it: JSON in, JSON
/// out, and every failure turned into a [RemoteFailure].
///
/// Adapter pattern: it wraps the `http` package (the adaptee) for the
/// gateways, so none of them reads a status code, a socket error or a
/// header. Its rules are the backend's contract (its OpenAPI document and
/// `docs/api-examples/`):
///
/// - every route is under `/api/v1`, after the [baseUrl] `main` gives it
///   (from `--dart-define=HEXA_API_BASE_URL`), so another server with the
///   same contract is only another URL;
/// - a route that needs a player gets `Authorization: Bearer <token>`;
/// - every error answers `{code, message}`; a 401 is `unauthenticated`, a
///   5xx is `serverError`, any other refusal is `rejected`;
/// - no connection, a refused connection or no complete answer within
///   [timeout] (one deadline for the whole call, the answer's body
///   included) is `offline`, and an answer that is not JSON is
///   `serverError`.
final class BackendApi {
  /// Creates the API at [baseUrl] (for example `http://localhost:3000`),
  /// calling through [client] and giving up on a call after [timeout].
  BackendApi(
    this._client,
    this.baseUrl, {
    this.timeout = const Duration(seconds: 10),
  });

  /// Creates the API at [baseUrl] over a new HTTP client of the platform,
  /// for `main`; the tests give their own client instead.
  BackendApi.connectedTo(Uri baseUrl) : this(http.Client(), baseUrl);

  final http.Client _client;

  /// Where the backend is served; the routes are under its `/api/v1`.
  final Uri baseUrl;

  /// How long a whole call may take, from sending the request to reading
  /// the end of the answer's body.
  final Duration timeout;

  static const _version = ['api', 'v1'];

  /// GETs the route [path] (its segments under `/api/v1`), with [query].
  Future<RemoteResult<Object?>> get(
    List<String> path, {
    Map<String, String> query = const {},
  }) => _send(http.Request('GET', _uri(path, query)));

  /// GETs the route [path] for the player [token] signs in.
  Future<RemoteResult<Object?>> getAs(AccessToken token, List<String> path) =>
      _send(_withToken(http.Request('GET', _uri(path, const {})), token));

  /// POSTs [body] as JSON to the route [path].
  Future<RemoteResult<Object?>> post(List<String> path, Object body) =>
      _send(_json(http.Request('POST', _uri(path, const {})), body));

  /// POSTs [body] as JSON to the route [path] for the player [token] signs
  /// in.
  Future<RemoteResult<Object?>> postAs(
    AccessToken token,
    List<String> path,
    Object body,
  ) => _send(
    _withToken(_json(http.Request('POST', _uri(path, const {})), body), token),
  );

  /// The failure of a call whose answer, a success, does not have the shape
  /// the contract promises: the gateways give it back instead of a value
  /// they cannot read.
  RemoteResult<TValue> unreadable<TValue>(String what) => RemoteResult.failure(
    RemoteFailure(
      RemoteFailureKind.serverError,
      code: 'UNREADABLE_RESPONSE',
      message: 'The backend answered something that is not $what.',
    ),
  );

  Uri _uri(List<String> path, Map<String, String> query) => baseUrl.replace(
    pathSegments: [
      ...baseUrl.pathSegments.where((segment) => segment.isNotEmpty),
      ..._version,
      ...path,
    ],
    queryParameters: query.isEmpty ? null : query,
  );

  http.Request _json(http.Request request, Object body) => request
    ..headers['Content-Type'] = 'application/json'
    ..body = jsonEncode(body);

  http.Request _withToken(http.Request request, AccessToken token) =>
      request..headers['Authorization'] = 'Bearer ${token.value}';

  Future<RemoteResult<Object?>> _send(http.Request request) async {
    request.headers['Accept'] = 'application/json';
    final http.Response response;
    try {
      response = await _exchange(request).timeout(timeout);
    } on TimeoutException {
      return _offline('The backend did not answer in time.');
    } on http.ClientException catch (error) {
      return _offline(error.message);
    } on IOException catch (error) {
      return _offline('$error');
    }
    final Object? body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      return _failure(
        RemoteFailureKind.serverError,
        'UNREADABLE_RESPONSE',
        'The backend answered ${response.statusCode} with no JSON.',
      );
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return RemoteResult.success(body);
    }
    final kind = _kindOf(response.statusCode);
    return switch (body) {
      {'code': final String code, 'message': final String message} => _failure(
        kind,
        code,
        message,
      ),
      _ => _failure(
        kind,
        'HTTP_${response.statusCode}',
        'The backend refused the request.',
      ),
    };
  }

  /// Sends [request] and reads the whole answer.
  Future<http.Response> _exchange(http.Request request) async =>
      http.Response.fromStream(await _client.send(request));

  RemoteFailureKind _kindOf(int status) => status == 401
      ? RemoteFailureKind.unauthenticated
      : status >= 500
      ? RemoteFailureKind.serverError
      : RemoteFailureKind.rejected;

  RemoteResult<Object?> _offline(String message) =>
      _failure(RemoteFailureKind.offline, 'NETWORK_UNREACHABLE', message);

  RemoteResult<Object?> _failure(
    RemoteFailureKind kind,
    String code,
    String message,
  ) => RemoteResult.failure(RemoteFailure(kind, code: code, message: message));
}
