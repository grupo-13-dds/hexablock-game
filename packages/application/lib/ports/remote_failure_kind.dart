/// Why a call to a remote service failed, in the terms a screen needs to
/// decide what to show.
///
/// Every remote port reports its failures with one of these, so no use case
/// or screen reads a status code or an exception.
enum RemoteFailureKind {
  /// The service could not be reached: no connection, a refused connection
  /// or no answer in time. Playing offline goes on; a sync is retried later.
  offline,

  /// The call needs a signed-in player and there is none: no token was kept
  /// on the device, the token expired, or the email or password is wrong.
  unauthenticated,

  /// The service refused the request as it was sent: bad input, a conflict
  /// (an email already registered) or something that does not exist.
  rejected,

  /// The service failed, or answered something the client cannot read.
  serverError,
}
