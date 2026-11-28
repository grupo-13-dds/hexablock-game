import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import '../ports/remote_result.dart';
import '../ports/signed_in_player.dart';
import '../use_case_decorator.dart';
import 'current_progress.dart';

/// Signs a player in (a login or a registration) and, when it succeeds,
/// syncs every game's progress with the backend, giving back what the
/// sign-in gave (API-01, API-02).
///
/// Decorator pattern: a concrete decorator over the sign-in, like
/// `ProgressSyncingUseCase` over a save. It applies the application's sync
/// policy, "a player who signs in gets their progress synced", so the
/// sign-in screen does not have to remember it. [TRequest] is the
/// sign-in's request: `LoginRequest` or `RegisterPlayerRequest`. A refused
/// sign-in runs no sync. A sync that fails is a [RemoteResult] failure this
/// decorator lets go: the sign-in still succeeded, and the next save or
/// launch sends everything again. `main` wraps the login and the
/// registration with it and one sync per game.
final class SignInSyncingUseCase<TRequest>
    extends UseCaseDecorator<TRequest, RemoteResult<SignedInPlayer>> {
  /// Wraps [inner], a sign-in, following each successful one with every
  /// use case of [syncs].
  SignInSyncingUseCase(
    super.inner,
    List<IUseCase<CurrentProgress, RemoteResult<Progress>>> syncs,
  ) : _syncs = List.unmodifiable(syncs);

  final List<IUseCase<CurrentProgress, RemoteResult<Progress>>> _syncs;

  @override
  Future<RemoteResult<SignedInPlayer>> execute(TRequest input) async {
    final result = await inner.execute(input);
    await result.fold<Future<void>>(
      onSuccess: (_) => Future.wait([
        for (final sync in _syncs) sync.execute(const CurrentProgress()),
      ]),
      onFailure: (_) async {},
    );
    return result;
  }
}
