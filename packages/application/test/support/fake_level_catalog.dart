import 'package:application/ports/i_level_catalog.dart';
import 'package:domain/engine/level_id.dart';

/// A level catalog kept in memory, for tests: the levels in the order they
/// were given.
final class FakeLevelCatalog<TLevel> implements ILevelCatalog<TLevel> {
  /// Creates the catalog of [levels], in their map order.
  FakeLevelCatalog(Map<LevelId, TLevel> levels) : _levels = Map.of(levels);

  final Map<LevelId, TLevel> _levels;

  @override
  Future<List<LevelId>> levelIds() async => List.of(_levels.keys);

  @override
  Future<TLevel> level(LevelId id) async {
    final level = _levels[id];
    if (level == null) {
      throw ArgumentError.value(id.value, 'id', 'is not in the catalog');
    }
    return level;
  }
}
