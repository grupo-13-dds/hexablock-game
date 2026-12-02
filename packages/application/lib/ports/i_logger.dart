/// Where the application writes what it logs.
///
/// Port: the application layer declares it, and an adapter implements it
/// (the console, a file or a logging service), so no use case or aspect
/// knows where a message ends up. The logging aspect (`LoggedUseCase`)
/// traces every use case's calls (§3.5). Beyond it, only two kinds of class
/// log, each a failure it deliberately absorbs so the player is not hurt:
/// failure-policy classes (`SyncProgressAfterSaveUseCase`, `SyncProgressAfterSignInUseCase`,
/// `KeepMatchAfterActionUseCase`, `RetryProgressSaveUseCase`, `SignInKeeper`) and
/// adapters at the edge (`JsonLevelCatalog`, `HttpProgressSyncGateway`, the
/// account and leaderboard presenters). Business code, the use cases and
/// the domain, never calls a logger.
abstract interface class ILogger {
  /// Writes [message].
  void log(String message);
}
