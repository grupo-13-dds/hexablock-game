import '../i_use_case.dart';
import '../ports/i_level_copy_repository.dart';
import '../ports/i_level_gateway.dart';
import '../ports/level_file.dart';
import '../ports/remote_result.dart';
import 'current_levels_request.dart';

/// Asks the backend for a level-based game's levels and keeps them on the
/// device when they are newer than the levels in use (FIT-18).
///
/// One class for every level-based game: `main` builds one per game with
/// that game's gateway and copy repository. The steps:
///
/// 1. It asks the gateway for the levels published now. The gateway checks
///    them, so a download in which a published level would not load comes
///    back as a failure.
/// 2. It keeps them only when their revision is higher than the levels in
///    use, so a backend with no levels yet, or with the same ones, changes
///    nothing, and the backend adding or removing a level (a higher
///    revision) replaces the whole list.
///
/// It gives back the levels in use after it ran. A failure to reach or read
/// the backend is given back as the [RemoteResult]'s failure; a failure to
/// write the copy is thrown, as the repository's errors are. Either way
/// the levels on the device stay as they were. The levels kept are played
/// from the next launch: the catalog is read when the app opens.
final class RefreshLevelsUseCase
    implements IUseCase<CurrentLevelsRequest, RemoteResult<LevelFile>> {
  /// Creates the use case, asking [_gateway] for the levels and keeping
  /// them through [_copies].
  const RefreshLevelsUseCase(this._gateway, this._copies);

  final ILevelGateway _gateway;
  final ILevelCopyRepository _copies;

  @override
  Future<RemoteResult<LevelFile>> execute(CurrentLevelsRequest input) async {
    final answer = await _gateway.latest();
    return answer.fold(
      onSuccess: _keepWhenNewer,
      onFailure: (failure) async => RemoteResult.failure(failure),
    );
  }

  Future<RemoteResult<LevelFile>> _keepWhenNewer(LevelFile latest) async {
    final inUse = await _copies.current();
    if (!latest.isNewerThan(inUse)) return RemoteResult.success(inUse);
    await _copies.keep(latest);
    return RemoteResult.success(latest);
  }
}
