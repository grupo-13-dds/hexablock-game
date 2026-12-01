import 'dart:convert';
import 'dart:io';

import 'package:application/ports/i_player_name_store.dart';
import 'package:domain/shared/optional.dart';

/// Keeps the signed-in player's username in one JSON file in the app's
/// private folder, so the menu names them between launches.
///
/// Adapter pattern: the adapter. The file system (`dart:io`) is the adaptee
/// and the application's [IPlayerNameStore] the target. The file is
/// `{"username": "<name>"}`, beside the token's file. As with the token, a
/// file it cannot read counts as no name kept: the player only has to sign
/// in again.
final class JsonFilePlayerNameStore implements IPlayerNameStore {
  /// Creates a store that keeps the username in the file at [_filePath].
  JsonFilePlayerNameStore(this._filePath);

  final String _filePath;

  @override
  Future<Optional<String>> read() async {
    final file = File(_filePath);
    if (!await file.exists()) return const Optional.none();
    try {
      return switch (jsonDecode(await file.readAsString())) {
        {'username': final String username} when username.trim().isNotEmpty =>
          Optional.of(username),
        _ => const Optional.none(),
      };
    } on FormatException {
      return const Optional.none();
    } on FileSystemException {
      return const Optional.none();
    }
  }

  /// Writes [username] to a temporary file and then puts it in place of the
  /// old one, so a crash while writing leaves the old file whole.
  @override
  Future<void> keep(String username) async {
    final file = File(_filePath);
    await file.parent.create(recursive: true);
    final temporary = File('$_filePath.tmp');
    await temporary.writeAsString(
      jsonEncode({'username': username}),
      flush: true,
    );
    await temporary.rename(file.path);
  }

  /// Deletes the file. A file already gone is what [clear] asks for, so it
  /// is not a failure: several syncs can get a refusal at once and each
  /// clears.
  @override
  Future<void> clear() async {
    final file = File(_filePath);
    try {
      await file.delete();
    } on FileSystemException {
      if (await file.exists()) rethrow;
    }
  }
}
