import 'package:domain/shared/progress.dart';

import '../../i_use_case.dart';
import '../../ports/remote_result.dart';
import '../../ports/signed_in_player.dart';
import '../../use_case_decorator.dart';
import '../current_progress_request.dart';

/// Signs a player in (a login or a registration) and, when it succeeds,
/// syncs every game's progress with the backend, giving back what the
/// sign-in gave (API-01, API-02).
///
/// Decorator pattern: a concrete decorator over the sign-in, like
/// `SyncProgressAfterSaveUseCase` over a save. It applies the application's
/// sync policy, "a player who signs in gets their progress synced", so the
/// sign-in screen does not have to remember it. [TRequest] is the
/// sign-in's request: `LogInRequest` or `RegisterPlayerRequest`. A refused
/// sign-in runs no sync. A sync that fails is a [RemoteResult] failure this
/// decorator lets go, and one that throws (a corrupt progress file, for
/// example) is caught silently, since the `LoggedUseCase` `main` puts
/// around each sync has already logged it: the sign-in still succeeded, no
/// game's sync stops another's, and the next save or launch sends
/// everything again. `main` wraps the login and the
/// registration with it and one sync per game.
final class SyncProgressAfterSignInUseCase<TRequest>
    extends UseCaseDecorator<TRequest, RemoteResult<SignedInPlayer>> {
  /// Wraps [inner], a sign-in, following each successful one with every
  /// use case of [syncs].
  SyncProgressAfterSignInUseCase(
    super.inner,
    List<IUseCase<CurrentProgressRequest, RemoteResult<Progress>>> syncs,
  ) : _syncs = List.unmodifiable(syncs);

  final List<IUseCase<CurrentProgressRequest, RemoteResult<Progress>>> _syncs;

  @override
  Future<RemoteResult<SignedInPlayer>> execute(TRequest input) async {
    final result = await inner.execute(input);
    await result.fold<Future<void>>(
      onSuccess: (_) =>
          Future.wait([for (final sync in _syncs) _syncWithoutFailing(sync)]),
      onFailure: (_) async {},
    );
    return result;
  }

  Future<void> _syncWithoutFailing(
    IUseCase<CurrentProgressRequest, RemoteResult<Progress>> sync,
  ) async {
    try {
      await sync.execute(const CurrentProgressRequest());
    } catch (_) {
      // Logged by the LoggedUseCase around the sync, and the sign-in already
      // succeeded, so the error stops here.
    }
  }
}
