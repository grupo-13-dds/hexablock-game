import 'package:application/ports/i_level_copy_repository.dart';
import 'package:application/ports/i_level_gateway.dart';
import 'package:application/ports/level_file.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/use_cases/current_levels_request.dart';
import 'package:application/use_cases/refresh_levels_use_case.dart';
import 'package:test/test.dart';

/// Answers the backend's levels it was given.
final class _FakeLevelGateway implements ILevelGateway {
  _FakeLevelGateway(this._latest);

  final LevelFile _latest;

  @override
  Future<RemoteResult<LevelFile>> latest() async =>
      RemoteResult.success(_latest);
}

/// Keeps the levels in use in memory.
final class _FakeLevelCopyRepository implements ILevelCopyRepository {
  _FakeLevelCopyRepository(this.inUse);

  LevelFile inUse;

  @override
  Future<LevelFile> current() async => inUse;

  @override
  Future<void> keep(LevelFile file) async => inUse = file;
}

void main() {
  group('RefreshLevelsUseCase', () {
    test(
      'should_keep_the_backend_levels_when_their_revision_is_higher',
      () async {
        // Rule: FIT-18.
        // Arrange
        const newer = LevelFile(20, '[]');
        final copies = _FakeLevelCopyRepository(const LevelFile(1, '[]'));
        final refresh = RefreshLevelsUseCase(_FakeLevelGateway(newer), copies);

        // Act
        await refresh.execute(const CurrentLevelsRequest());

        // Assert
        expect(copies.inUse, same(newer));
      },
    );

    test(
      'should_keep_the_levels_in_use_when_the_backend_revision_is_not_higher',
      () async {
        // Rule: FIT-18.
        // Arrange
        const inUse = LevelFile(1, '[]');
        final copies = _FakeLevelCopyRepository(inUse);
        final refresh = RefreshLevelsUseCase(
          _FakeLevelGateway(const LevelFile(0, '[]')),
          copies,
        );

        // Act
        await refresh.execute(const CurrentLevelsRequest());

        // Assert
        expect(copies.inUse, same(inUse));
      },
    );
  });
}
