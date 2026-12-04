import '../../../geometry/i_coord.dart';
import 'i_merge_event.dart';
import 'i_merge_event_visitor.dart';

/// One slide moved tiles: [moves] holds each tile that moved, by the cell it
/// left, to the cell it reached. A tile that merged into another reached
/// that tile's cell; a tile that stayed is not in it.
///
/// Observer pattern: an event the session publishes to its observers.
/// Visitor pattern: a concrete element of the Merge family. It carries the
/// paths because the board after the move holds only where tiles ended.
final class TilesSlid implements IMergeEvent {
  /// Creates the event for the tiles that moved, in [moves].
  const TilesSlid(this.moves);

  /// Each moved tile, by the cell it left, to the cell it reached.
  final Map<ICoord, ICoord> moves;

  @override
  String get name => 'TilesSlid';

  @override
  void accept(IMergeEventVisitor visitor) => visitor.visitSlid(this);
}
