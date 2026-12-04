import 'dart:io';

import 'package:application/ports/i_settings_repository.dart';
import 'package:application/use_cases/app_settings.dart';

import '../mappers/settings_json_mapper.dart';

/// Keeps the app's settings in one JSON file on the device.
///
/// Repository pattern: the [ISettingsRepository] of the app. A file that is
/// missing or cannot be read gives the default settings, so the app always
/// opens; a write goes to a temporary file first and replaces the kept one
/// in one step, so a write cut short never leaves half a file, and writes
/// run one after another.
final class JsonFileSettingsRepository implements ISettingsRepository {
  /// Creates the repository keeping its file at [_filePath].
  JsonFileSettingsRepository(this._filePath);

  final String _filePath;
  static const _mapper = SettingsJsonMapper();

  @override
  Future<AppSettings> load() async {
    final file = File(_filePath);
    if (!await file.exists()) return const AppSettings();
    try {
      return _mapper.fromJson(await file.readAsString());
    } on FormatException {
      return const AppSettings();
    } on FileSystemException {
      return const AppSettings();
    }
  }

  /// The write in progress, so the next one waits for it: two quick changes
  /// never share the temporary file.
  Future<void> _pending = Future<void>.value();

  @override
  Future<void> save(AppSettings settings) {
    final next = _pending.then((_) => _write(settings));
    _pending = next.then((_) {}, onError: (Object _) {});
    return next;
  }

  Future<void> _write(AppSettings settings) async {
    final file = File(_filePath);
    await file.parent.create(recursive: true);
    final temporary = File('$_filePath.tmp');
    await temporary.writeAsString(_mapper.toJson(settings), flush: true);
    await temporary.rename(_filePath);
  }
}
