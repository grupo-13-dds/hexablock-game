import 'remote_failure_kind.dart';

/// Why one call to a remote service failed: its [kind], and the service's
/// own [code] and [message] when it sent them.
///
/// Value Object: immutable. A screen branches on [kind]; [code] is the
/// backend's stable error code (`INVALID_CREDENTIALS`,
/// `EMAIL_ALREADY_REGISTERED`) or one of the client's own, for failures the
/// service never saw ([RemoteFailure.notSignedIn], or an adapter's
/// `NETWORK_UNREACHABLE`).
final class RemoteFailure {
  /// Creates a failure of [kind], with its [code] and [message].
  const RemoteFailure(this.kind, {required this.code, required this.message});

  /// The failure of a call that needs a signed-in player when no token is
  /// kept on the device: it never reaches the service.
  const RemoteFailure.notSignedIn()
    : kind = RemoteFailureKind.unauthenticated,
      code = 'NOT_SIGNED_IN',
      message = 'No player is signed in on this device.';

  /// What kind of failure it is.
  final RemoteFailureKind kind;

  /// The stable code of the failure.
  final String code;

  /// A message for a log or a developer; screens show their own text.
  final String message;

  /// A short line for the log: the kind and the code only. The [message]
  /// is left out, since the backend's or the network's text can name an
  /// email or a host, and `LoggedUseCase` logs every result.
  @override
  String toString() => 'RemoteFailure(${kind.name}, $code)';
}
