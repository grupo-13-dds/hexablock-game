import 'target_reached.dart';
import 'tile_spawned.dart';
import 'tiles_merged.dart';
import 'tiles_slid.dart';

/// One reaction per kind of Merge event.
///
/// Visitor pattern: the visitor. An observer that turns a move's events into
/// something else (animation steps, sounds) implements it, and each event
/// picks its method through `IMergeEvent.accept`.
abstract interface class IMergeEventVisitor {
  /// Reacts to tiles that moved in a slide.
  void visitSlid(TilesSlid event);

  /// Reacts to equal tiles merged by a slide.
  void visitMerged(TilesMerged event);

  /// Reacts to a new tile.
  void visitSpawned(TileSpawned event);

  /// Reacts to a merge that made the target tile (MRG-08).
  void visitTargetReached(TargetReached event);
}
