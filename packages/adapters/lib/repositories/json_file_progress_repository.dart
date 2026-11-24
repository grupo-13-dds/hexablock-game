import 'dart:io';

import 'package:application/ports/i_progress_repository.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';

import '../mappers/progress_json_mapper.dart';

/// Keeps each game's progress on the device, one JSON file per game, so it
/// survives closing the app (APP-09).
///
/// Adapter pattern: the adapter. The file system (`dart:io`) is the adaptee
/// and the application's [IProgressRepository] the target, so the use cases
/// never know where the progress lives. `main` passes the folder; the
/// format is [ProgressJsonMapper]'s.
final class JsonFileProgressRepository implements IProgressRepository {
  /// Creates a store that keeps its files in the folder at [folderPath],
  /// creating the folder on the first save.
  JsonFileProgressRepository(this._folderPath);

  /// The folder that holds one `<gameId>_progress.json` file per game.
  final String _folderPath;

  static const _mapper = ProgressJsonMapper();

  /// The progress saved for [gameId]; an empty one when no file was saved.
  ///
  /// Throws [FormatException] when the file can't be read as a progress,
  /// rather than starting over and losing the player's progress on the next
  /// save.
  @override
  Future<Progress> load(GameId gameId) async {
    final file = _fileOf(gameId);
    if (!await file.exists()) return Progress();
    return _mapper.fromJson(await file.readAsString());
  }

  /// Writes [progress] to a temporary file and then puts it in place of the
  /// old one, so a crash while writing leaves the old file whole.
  @override
  Future<void> save(GameId gameId, Progress progress) async {
    await Directory(_folderPath).create(recursive: true);
    final file = _fileOf(gameId);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(_mapper.toJson(progress), flush: true);
    await temporary.rename(file.path);
  }

  File _fileOf(GameId gameId) => File(
    '$_folderPath${Platform.pathSeparator}${gameId.value}_progress.json',
  );
}
