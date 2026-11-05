import '../capabilities/i_rotatable.dart';
import '../contracts/i_clonable.dart';
import '../geometry/hex_coord.dart';
import '../geometry/i_hex_shape.dart';

/// A footprint (a shape around the origin) plus the cell that fills it.
///
/// Prototype pattern: implements [IClonable]. It is immutable, so rotating
/// returns a new piece. It has a footprint but is not a node of the shape
/// composite: a shape is geometry only, and the fill is game content, so the
/// two are kept apart and combined here.
final class Piece<TCell extends IClonable<TCell>>
    implements IRotatable<Piece<TCell>>, IClonable<Piece<TCell>> {
  /// Creates a piece whose cells are [footprint], each holding [fill].
  const Piece(this.footprint, this.fill);

  /// The coordinates the piece covers, relative to its anchor.
  final IHexShape footprint;

  /// The cell placed on every covered coordinate.
  final TCell fill;

  /// The coordinates the piece covers when its origin sits on [anchor].
  Iterable<HexCoord> cellsAt(HexCoord anchor) =>
      footprint.translated(anchor).cells;

  @override
  Piece<TCell> rotated(int steps) =>
      Piece<TCell>(footprint.rotated(steps), fill);

  /// Returns an equal new piece: the footprint is cloned, and so is the fill,
  /// through the `TCell` bound.
  @override
  Piece<TCell> clone() => Piece<TCell>(footprint.clone(), fill.clone());

  /// Value Object pattern: equal when the footprints cover the same
  /// coordinates and the fills are equal.
  @override
  bool operator ==(Object other) =>
      other is Piece<TCell> &&
      other.footprint == footprint &&
      other.fill == fill;

  @override
  int get hashCode => Object.hash(footprint, fill);
}
