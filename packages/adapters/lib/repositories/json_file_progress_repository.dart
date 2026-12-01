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
///
/// One game's loads, saves and updates never overlap: a play that ends a
/// match and the sync that follows it both read, change and write the same
/// file, so each waits for the ones before it, game by game (a game's file
/// is never touched by two at once, while two games do not wait for each
/// other). An update runs its load, its change and its save inside one turn
/// of that queue, so no other save lands between them. A failed one reaches
/// its caller and never blocks the next.
final class JsonFileProgressRepository implements IProgressRepository {
  /// Creates a store that keeps its files in the folder at [folderPath],
  /// creating the folder on the first save.
  JsonFileProgressRepository(this._folderPath);

  /// The folder that holds one `<gameId>_progress.json` file per game.
  final String _folderPath;

  static const _mapper = ProgressJsonMapper();

  /// The last load, save or update asked for, by game; the next one waits for
  /// it.
  final Map<String, Future<void>> _pending = {};

  /// The progress saved for [gameId]; an empty one when no file was saved.
  ///
  /// Throws [FormatException] when the file can't be read as a progress,
  /// rather than starting over and losing the player's progress on the next
  /// save.
  @override
  Future<Progress> load(GameId gameId) =>
      _afterPending(gameId, () => _read(gameId));

  /// Writes [progress] to a temporary file and then puts it in place of the
  /// old one, so a crash while writing leaves the old file whole.
  @override
  Future<void> save(GameId gameId, Progress progress) =>
      _afterPending(gameId, () => _write(gameId, progress));

  /// Reads, changes and writes the progress of [gameId] in one turn of its
  /// queue, writing only when [change] answers another progress.
  @override
  Future<Progress> update(
    GameId gameId,
    Progress Function(Progress saved) change,
  ) => _afterPending(gameId, () async {
    final saved = await _read(gameId);
    final changed = change(saved);
    if (!identical(changed, saved)) await _write(gameId, changed);
    return changed;
  });

  Future<Progress> _read(GameId gameId) async {
    final file = _fileOf(gameId);
    if (!await file.exists()) return Progress();
    return _mapper.fromJson(await file.readAsString());
  }

  Future<void> _write(GameId gameId, Progress progress) async {
    await Directory(_folderPath).create(recursive: true);
    final file = _fileOf(gameId);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(_mapper.toJson(progress), flush: true);
    await temporary.rename(file.path);
  }

  /// Runs [action] once every earlier load, save and update of [gameId] has
  /// finished, failed or not.
  Future<TResult> _afterPending<TResult>(
    GameId gameId,
    Future<TResult> Function() action,
  ) {
    final previous = _pending.putIfAbsent(gameId.value, Future<void>.value);
    final next = previous.then((_) => action());
    _pending[gameId.value] = next.then((_) {}, onError: (Object _) {});
    return next;
  }

  File _fileOf(GameId gameId) => File(
    '$_folderPath${Platform.pathSeparator}${gameId.value}_progress.json',
  );
}
