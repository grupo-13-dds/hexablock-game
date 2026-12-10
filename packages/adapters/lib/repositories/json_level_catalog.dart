import 'dart:convert';

import 'package:application/ports/i_level_catalog.dart';
import 'package:domain/engine/level_id.dart';

import '../mappers/i_level_json_mapper.dart';

/// The levels of one level-based game, read from a JSON list of level
/// records in the format the team agreed with the backend (Q-4).
///
/// It implements the application's [ILevelCatalog] port. Each record is the
/// backend's envelope (`levelId`, `order`, `published`, and others it
/// ignores) around a game's `content`, which the [ILevelJsonMapper] `main`
/// gives it turns into the game's level. It plays the levels by `order`,
/// hides an unpublished one, and leaves out one whose record or content is
/// refused, so a broken level never reaches a match. A level left out is
/// left out silently (FIT-17): a malformed record, a refused content and a
/// repeated `levelId` (the first level that loads owns it; the spaces
/// around an id are not part of it) are skipped, and the others stay
/// playable. The bundled file is checked by this class's tests, so a level
/// shipped with the app is never left out. It is given the file's
/// text, not a path: reading the bundled asset belongs to the framework
/// (`main`), and the same catalog reads the backend's list. A download is
/// read with [JsonLevelCatalog.strict], which refuses the whole file
/// instead of leaving a published level out (FIT-18).
///
/// [TLevel] is the game's level type, the one [ILevelCatalog] already
/// carries: `FitLevel` today, Sort's level type later (APP-05). Without it,
/// either the catalog would give back `Object` and every caller would cast,
/// or each game would copy the envelope reading. Bounded by `Object`, like
/// `StartLevelUseCase`'s, because a level is never null.
final class JsonLevelCatalog<TLevel extends Object>
    implements ILevelCatalog<TLevel> {
  /// Reads the levels in [json], a list of level records, with [mapper],
  /// leaving out silently each record it cannot play (FIT-17).
  ///
  /// Throws [FormatException] when [json] is not a JSON list.
  factory JsonLevelCatalog(String json, ILevelJsonMapper<TLevel> mapper) =>
      JsonLevelCatalog._read(json, mapper, _leaveOut);

  /// Reads the levels in [json] like the default constructor, but refuses
  /// the whole file when any published record would be left out, or when
  /// no level is playable: a download from the backend is kept only when
  /// every level it publishes loads, and when it publishes one (FIT-18). An
  /// unpublished record is still hidden.
  ///
  /// Throws [FormatException] when [json] is not a JSON list, when a
  /// published record is malformed, refused or repeats a `levelId`, or when
  /// no record is published.
  factory JsonLevelCatalog.strict(
    String json,
    ILevelJsonMapper<TLevel> mapper,
  ) {
    final catalog = JsonLevelCatalog._read(json, mapper, _refuse);
    if (catalog._levels.isEmpty) {
      throw FormatException('the level file has no playable level', json);
    }
    return catalog;
  }

  /// Reads [json] with [mapper], handing each record that cannot be played
  /// to [leftOut], which skips it or refuses the file.
  factory JsonLevelCatalog._read(
    String json,
    ILevelJsonMapper<TLevel> mapper,
    void Function(Object? record, String why) leftOut,
  ) {
    final records = switch (jsonDecode(json)) {
      final List<Object?> list => list,
      _ => throw FormatException('the level file must be a JSON list', json),
    };
    // Three lists side by side, one entry per playable level.
    final ids = <LevelId>[];
    final orders = <int>[];
    final levels = <TLevel>[];
    for (final record in records) {
      switch (record) {
        case {'published': false}:
          continue;
        case {
              'levelId': final String id,
              'order': final int order,
              'published': true,
              'content': final Map<String, Object?> content,
            }
            when id.trim().isNotEmpty:
          // Spaces around an id are not part of it, so "a" and "a " are
          // one level and the repeat below catches them (FIT-17).
          final levelId = LevelId(id.trim());
          // The first level that loads owns its id; a refused or malformed
          // record before it claims nothing, so a later copy stays playable.
          if (ids.contains(levelId)) {
            leftOut(record, 'its levelId repeats an earlier level');
            continue;
          }
          try {
            levels.add(mapper.fromJson(levelId, content));
            ids.add(levelId);
            orders.add(order);
          } on FormatException {
            // A refused level is left out, or the file refused.
            leftOut(record, 'its level is refused');
          }
        default:
          // A malformed record is left out, or the file refused.
          leftOut(record, 'it is not a level record');
      }
    }
    final byOrder = [for (var i = 0; i < ids.length; i++) i]
      ..sort((a, b) => orders[a].compareTo(orders[b]));
    return JsonLevelCatalog._({for (final i in byOrder) ids[i]: levels[i]});
  }

  JsonLevelCatalog._(this._levels);

  /// Skips a record that cannot be played (FIT-17).
  static void _leaveOut(Object? record, String why) {}

  /// Refuses the file for a record that cannot be played (FIT-18).
  static Never _refuse(Object? record, String why) => throw FormatException(
    'a published record cannot be played: $why',
    record,
  );

  /// The playable levels by id, in the level order.
  final Map<LevelId, TLevel> _levels;

  @override
  Future<List<LevelId>> levelIds() async => _levels.keys.toList();

  @override
  Future<TLevel> level(LevelId id) async =>
      _levels[id] ??
      (throw ArgumentError.value(id, 'id', 'is not a playable level'));
}
