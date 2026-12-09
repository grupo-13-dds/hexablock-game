import 'level_file.dart';

/// Where one level-based game's levels in use are kept on the device: the
/// file bundled with the app, or a newer copy downloaded from the backend
/// (FIT-18).
///
/// Port: the application layer declares it, and an adapter implements it
/// (a JSON file in the app's folder, next to the bundled asset). `main`
/// builds one per game.
abstract interface class ILevelCopyRepository {
  /// The levels in use: the newer of the bundled file and the device copy.
  Future<LevelFile> current();

  /// Keeps [file] as the device copy, in place of the one before it in one
  /// step, so a failure on the way leaves the previous copy whole.
  Future<void> keep(LevelFile file);
}
