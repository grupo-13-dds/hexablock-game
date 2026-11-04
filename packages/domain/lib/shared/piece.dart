import '../capabilities/i_rotatable.dart';
import '../contracts/i_clonable.dart';
import '../geometry/hex_coord.dart';
import '../geometry/i_hex_shape_component.dart';

/// A footprint (a shape around the origin) plus the cell that fills it.
///
/// Prototype pattern: implements [IClonable]. It is immutable, so rotating
/// returns a new piece. It has a footprint but is not a node of the shape
/// composite (D-28).
final class Piece<TCell extends Object>
    implements IRotatable<Piece<TCell>>, IClonable<Piece<TCell>> {
  /// Creates a piece whose cells are [footprint], each holding [fill].
  const Piece(this.footprint, this.fill);

  /// The coordinates the piece covers, relative to its anchor.
  final IHexShapeComponent footprint;

  /// The cell placed on every covered coordinate.
  final TCell fill;

  /// The coordinates the piece covers when its origin sits on [anchor].
  Iterable<HexCoord> cellsAt(HexCoord anchor) =>
      footprint.translated(anchor).cells;

  @override
  Piece<TCell> rotated(int steps) =>
      Piece<TCell>(footprint.rotated(steps), fill);

  /// Returns an equal piece; the fill is cloned when it is [IClonable].
  @override
  Piece<TCell> clone() {
    final f = fill;
    final copy = f is IClonable<Object?> ? f.clone() as TCell : f;
    return Piece<TCell>(footprint, copy);
  }
}
