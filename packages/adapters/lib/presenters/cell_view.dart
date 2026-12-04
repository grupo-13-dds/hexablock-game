import 'cell_key.dart';
import 'polygon.dart';

/// One board cell to draw: its key and its polygon.
///
/// Every game's view model draws its board with these: a screen paints the
/// [polygon], finds the cell under a finger with it, and names the cell by
/// its [key] in what it sends back and in what it looks up (a fill, a tile,
/// a motion). Immutable.
final class CellView {
  /// Creates the view of the cell named [key], drawn as [polygon].
  const CellView(this.key, this.polygon);

  /// The cell's name, the same in the view model, an input and a motion.
  final CellKey key;

  /// The cell's shape, in layout units.
  final Polygon polygon;
}
