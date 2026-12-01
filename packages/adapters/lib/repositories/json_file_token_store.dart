import 'dart:convert';
import 'dart:io';

import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_token_store.dart';
import 'package:domain/shared/optional.dart';

/// Keeps the signed-in player's token in one JSON file in the app's private
/// folder, so the player stays signed in between launches.
///
/// Adapter pattern: the adapter. The file system (`dart:io`) is the adaptee
/// and the application's [ITokenStore] the target. The file is
/// `{"value": "<token>", "expiresAt": "<ISO 8601>"}`. It is not encrypted:
/// only the app can read its private folder on an unrooted phone, and the
/// token expires in 7 days. A secure store (the platform's keychain) is a
/// new adapter of the same port and one line in `main`.
///
/// Unlike the progress, a file it cannot read counts as nobody signed in:
/// the player only has to sign in again, and nothing else is lost.
final class JsonFileTokenStore implements ITokenStore {
  /// Creates a store that keeps the token in the file at [_filePath].
  JsonFileTokenStore(this._filePath);

  final String _filePath;

  @override
  Future<Optional<AccessToken>> read() async {
    final file = File(_filePath);
    if (!await file.exists()) return const Optional.none();
    try {
      return switch (jsonDecode(await file.readAsString())) {
        {'value': final String value, 'expiresAt': final String expiresAt}
            when value.trim().isNotEmpty =>
          Optional.of(AccessToken(value, DateTime.parse(expiresAt))),
        _ => const Optional.none(),
      };
    } on FormatException {
      return const Optional.none();
    } on FileSystemException {
      return const Optional.none();
    }
  }

  /// Writes [token] to a temporary file and then puts it in place of the
  /// old one, so a crash while writing leaves the old file whole.
  @override
  Future<void> keep(AccessToken token) async {
    final file = File(_filePath);
    await file.parent.create(recursive: true);
    final temporary = File('$_filePath.tmp');
    await temporary.writeAsString(
      jsonEncode({
        'value': token.value,
        'expiresAt': token.expiresAt.toUtc().toIso8601String(),
      }),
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
