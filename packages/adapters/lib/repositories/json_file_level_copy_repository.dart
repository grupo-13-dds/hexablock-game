import 'dart:convert';
import 'dart:io';

import 'package:application/ports/i_level_copy_repository.dart';
import 'package:application/ports/level_file.dart';

/// Keeps one level-based game's downloaded levels in a JSON file on the
/// device, and chooses between them and the levels bundled with the app
/// (FIT-18).
///
/// Adapter pattern: the adapter. The file system (`dart:io`) is the adaptee
/// and the application's [ILevelCopyRepository] the target. `main` gives it
/// the copy's path and the bundled file's text, which it reads from the
/// app's assets. The copy is written as the backend answered it,
/// `{"latestRevision": …, "levels": […]}`, through a temporary file put in
/// place of the old one, so a crash while writing leaves the old copy
/// whole. The bundled file's revision is the highest `revision` among its
/// records.
///
/// A copy that cannot be read (a file changed by hand, bytes that are not
/// text, a file the app may not open) is passed over for the bundled
/// levels, so the app always opens with levels. The use case writes the
/// copy once per launch, after reading it, so no queue orders its reads and
/// writes.
final class JsonFileLevelCopyRepository implements ILevelCopyRepository {
  /// Creates the repository for the copy at [_path], with [bundledRecords],
  /// the level records bundled with the app.
  JsonFileLevelCopyRepository(this._path, String bundledRecords)
    : _bundled = LevelFile(_highestRevision(bundledRecords), bundledRecords);

  final String _path;
  final LevelFile _bundled;

  @override
  Future<LevelFile> current() async {
    final copy = await _readCopy();
    return copy.isNewerThan(_bundled) ? copy : _bundled;
  }

  @override
  Future<void> keep(LevelFile file) async {
    final copy = File(_path);
    await copy.parent.create(recursive: true);
    final temporary = File('$_path.tmp');
    await temporary.writeAsString(
      '{"latestRevision":${file.revision},"levels":${file.records}}',
      flush: true,
    );
    await temporary.rename(_path);
  }

  /// The copy on the device; the bundled levels when there is none or it
  /// cannot be read, which [current] then keeps.
  Future<LevelFile> _readCopy() async {
    final copy = File(_path);
    if (!await copy.exists()) return _bundled;
    try {
      return switch (jsonDecode(await copy.readAsString())) {
        {
          'latestRevision': final int revision,
          'levels': final List<Object?> levels,
        } =>
          LevelFile(revision, jsonEncode(levels)),
        _ => _bundled,
      };
    } on FormatException {
      return _bundled;
    } on FileSystemException {
      // A copy that cannot be read as text, or at all.
      return _bundled;
    }
  }

  /// The highest `revision` among the level records in [records]; 0 when
  /// none has one.
  static int _highestRevision(String records) => switch (jsonDecode(records)) {
    final List<Object?> list => list.fold(
      0,
      (highest, record) => switch (record) {
        {'revision': final int revision} when revision > highest => revision,
        _ => highest,
      },
    ),
    _ => 0,
  };
}
