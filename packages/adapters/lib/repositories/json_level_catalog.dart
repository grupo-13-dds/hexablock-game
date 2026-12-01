import 'dart:convert';

import 'package:application/ports/i_level_catalog.dart';
import 'package:application/ports/i_logger.dart';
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
/// refused, so a broken level never reaches a match. A level is never left
/// out in silence (FIT-17): a malformed record (by its `levelId`, or by its
/// position when it has none), a refused content and a repeated `levelId`
/// (the first level that loads owns it) are each logged through
/// the [ILogger] `main` gives it, so whoever designs the levels learns which
/// one went missing and why. An unpublished level is hidden on purpose and
/// logs nothing. It is given the file's
/// text, not a path: reading the bundled asset belongs to the framework
/// (`main`), and the same catalog can read the backend's list later (4.4).
///
/// [TLevel] is the game's level type, the one [ILevelCatalog] already
/// carries: `FitLevel` today, Sort's level type later (APP-05). Without it,
/// either the catalog would give back `Object` and every caller would cast,
/// or each game would copy the envelope reading. Bounded by `Object`, like
/// `StartLevelUseCase`'s, because a level is never null.
final class JsonLevelCatalog<TLevel extends Object>
    implements ILevelCatalog<TLevel> {
  /// Reads the levels in [json], a list of level records, with [mapper],
  /// logging each level it leaves out through [logger].
  ///
  /// Throws [FormatException] when [json] is not a JSON list.
  factory JsonLevelCatalog(
    String json,
    ILevelJsonMapper<TLevel> mapper,
    ILogger logger,
  ) {
    final records = switch (jsonDecode(json)) {
      final List<Object?> list => list,
      _ => throw FormatException('the level file must be a JSON list', json),
    };
    // Three lists side by side, one entry per playable level.
    final ids = <LevelId>[];
    final orders = <int>[];
    final levels = <TLevel>[];
    for (var position = 1; position <= records.length; position++) {
      switch (records[position - 1]) {
        case {'published': false}:
          continue;
        case {
              'levelId': final String id,
              'order': final int order,
              'published': true,
              'content': final Map<String, Object?> content,
            }
            when id.trim().isNotEmpty:
          final levelId = LevelId(id);
          // The first level that loads owns its id; a refused or malformed
          // record before it claims nothing, so a later copy stays playable.
          if (ids.contains(levelId)) {
            logger.log('level $id left out: its levelId is repeated');
            continue;
          }
          try {
            levels.add(mapper.fromJson(levelId, content));
            ids.add(levelId);
            orders.add(order);
          } on FormatException catch (error) {
            // A refused level is left out; the others stay playable.
            logger.log('level $id left out: ${error.message}');
          }
        case {'levelId': final String id} when id.trim().isNotEmpty:
          logger.log('level $id left out: it is not a level record');
        default:
          logger.log(
            'level record $position left out: it is not a level record',
          );
      }
    }
    final byOrder = [for (var i = 0; i < ids.length; i++) i]
      ..sort((a, b) => orders[a].compareTo(orders[b]));
    return JsonLevelCatalog._({for (final i in byOrder) ids[i]: levels[i]});
  }

  JsonLevelCatalog._(this._levels);

  /// The playable levels by id, in the level order.
  final Map<LevelId, TLevel> _levels;

  @override
  Future<List<LevelId>> levelIds() async => _levels.keys.toList();

  @override
  Future<TLevel> level(LevelId id) async =>
      _levels[id] ??
      (throw ArgumentError.value(id, 'id', 'is not a playable level'));
}
