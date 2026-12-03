import 'dart:convert';
import 'dart:io';

import 'package:application/ports/i_saved_match_repository.dart';
import 'package:domain/engine/saved_match.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/shared/optional.dart';

import '../mappers/i_saved_match_json_mapper.dart';

/// Keeps one game's unfinished match on the device, in one JSON file, so
/// it survives closing the app (LIN-13, MRG-13) with no network.
///
/// Adapter pattern: the adapter. The file system (`dart:io`) is the adaptee
/// and the application's [ISavedMatchRepository] the target. It writes what
/// every `SavedMatch` shares (the timeline's lists, where the match
/// stands, the phase, the move count, the time) and hands each state and
/// move to the game's [ISavedMatchJsonMapper], so the same class keeps
/// Lines' and Merge's matches. `main` gives each game its own file and
/// mapper.
///
/// Writes never overlap. The decorator awaits each save, but two actions
/// can still run close together (a move, and the pause when the app is
/// hidden), so two saves of one file could run at once and leave it half
/// written; each save, clear and load here waits
/// for the ones before it, and a save writes a temporary file first and
/// then puts it in place of the old one, so a crash while writing leaves
/// the last match whole. A failed write reaches its caller and never blocks
/// the next one.
///
/// Reading never fails the game: a missing, empty or unreadable file, or
/// one written in another format version (the mapper's `version`), reads as
/// nothing saved, so the game starts a new match (LIN-13, MRG-13). A file
/// that parses but holds a match the game cannot rebuild throws here, and
/// `OpenGameUseCase` forgets it and starts a new match.
final class JsonFileSavedMatchRepository<TMove, TState>
    implements ISavedMatchRepository<TMove, TState> {
  /// Creates the store that keeps its match in the file at [_path], in the
  /// format of [_mapper]; the file's folder is created on the first save.
  JsonFileSavedMatchRepository(this._path, this._mapper);

  final String _path;
  final ISavedMatchJsonMapper<TMove, TState> _mapper;

  /// The last read, write or clear asked for; the next one waits for it.
  Future<void> _pending = Future<void>.value();

  @override
  Future<Optional<SavedMatch<TMove, TState>>> load() {
    final read = _pending.then((_) => _read());
    _pending = read.then((_) {}, onError: (Object _) {});
    return read;
  }

  @override
  Future<void> save(SavedMatch<TMove, TState> savedMatch) async {
    final text = jsonEncode(_encode(savedMatch));
    await _afterPending(() async {
      final file = File(_path);
      await file.parent.create(recursive: true);
      final temporary = File('$_path.tmp');
      await temporary.writeAsString(text, flush: true);
      await temporary.rename(_path);
    });
  }

  @override
  Future<void> clear() => _afterPending(() async {
    final file = File(_path);
    if (await file.exists()) await file.delete();
  });

  /// Runs [write] once every earlier write has finished, failed or not.
  Future<void> _afterPending(Future<void> Function() write) {
    final next = _pending.then((_) => write());
    _pending = next.catchError((Object _) {});
    return next;
  }

  /// The kept match, or nothing when the file is missing, empty, cannot be
  /// read from the disk or as text, or holds no match of this format.
  Future<Optional<SavedMatch<TMove, TState>>> _read() async {
    final file = File(_path);
    try {
      if (!await file.exists()) return const Optional.none();
      final text = await file.readAsString();
      if (text.trim().isEmpty) return const Optional.none();
      return _decode(text);
    } on FileSystemException {
      return const Optional.none();
    } on FormatException {
      return const Optional.none();
    } on ArgumentError {
      return const Optional.none();
    }
  }

  Map<String, Object?> _encode(SavedMatch<TMove, TState> savedMatch) => {
    'version': _mapper.version,
    'states': [
      for (final state in savedMatch.states) _mapper.stateToJson(state),
    ],
    'moves': [for (final move in savedMatch.moves) _mapper.moveToJson(move)],
    'done': savedMatch.done,
    'phase': savedMatch.phase.name,
    'movesPlayed': savedMatch.movesPlayed,
    'elapsedMicroseconds': savedMatch.elapsed.inMicroseconds,
  };

  Optional<SavedMatch<TMove, TState>> _decode(String text) {
    return switch (jsonDecode(text)) {
      {
        'version': final int version,
        'states': final List<Object?> states,
        'moves': final List<Object?> moves,
        'done': final int done,
        'phase': final String phase,
        'movesPlayed': final int movesPlayed,
        'elapsedMicroseconds': final int elapsed,
      }
          when version == _mapper.version =>
        Optional.of(
          SavedMatch<TMove, TState>(
            states: [
              for (final state in states) _mapper.stateFromJson(_map(state)),
            ],
            moves: [for (final move in moves) _mapper.moveFromJson(_map(move))],
            done: done,
            phase: _phase(phase),
            movesPlayed: movesPlayed,
            elapsed: Duration(microseconds: elapsed),
          ),
        ),
      _ => const Optional.none(),
    };
  }

  Map<String, Object?> _map(Object? json) => switch (json) {
    final Map<String, Object?> map => map,
    _ => throw FormatException('a saved state or move must be an object', json),
  };

  MatchPhase _phase(String name) => MatchPhase.values.firstWhere(
    (phase) => phase.name == name,
    orElse: () => throw FormatException('not a match phase', name),
  );
}
