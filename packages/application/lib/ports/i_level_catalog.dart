import 'package:domain/engine/level_id.dart';

/// The playable levels of one level-based game (Fit, and Sort later), in
/// the level order.
///
/// Port: the application layer declares it, and an adapter implements it
/// (levels bundled with the app as files, then kept up to date from the
/// backend), so the use cases never know where levels come from or how they
/// are written down. Which levels are playable is the adapter's concern: it
/// lists only those. [TLevel] is the game's own level type (`FitLevel`); the
/// catalog never looks inside it.
abstract interface class ILevelCatalog<TLevel> {
  /// The ids of the playable levels, in the level order: the first is level
  /// 1.
  Future<List<LevelId>> levelIds();

  /// The level whose id is [id].
  ///
  /// Throws [ArgumentError] when [id] is not one of [levelIds].
  Future<TLevel> level(LevelId id);
}
