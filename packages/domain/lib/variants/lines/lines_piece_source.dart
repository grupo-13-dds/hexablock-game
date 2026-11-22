import '../../contracts/i_random_source.dart';
import '../../geometry/i_coord.dart';
import '../../geometry/i_grid_geometry.dart';
import '../../geometry/shape_cell.dart';
import '../../geometry/shape_composite.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/piece.dart';
import 'color.dart';

/// The pieces of Hexa Lines, every one equally likely (LIN-03).
///
/// Strategy pattern: a concrete [IPieceSource]. It owns the polyhex catalog
/// and draws from it itself, one chance in six for each piece. The shapes
/// are built from the grid it is given (its origin, its first direction and
/// its last one), so it names no coordinate class: on a hexagonal grid they
/// are the assignment's polyhexes. It remembers nothing between draws: what
/// comes next is decided by the generator the state hands it.
final class LinesPieceSource implements IPieceSource<Piece<Color>> {
  /// Creates the source with the catalog of Hexa Lines on [geometry]'s grid.
  LinesPieceSource(IGridGeometry geometry) : this._(_catalog(geometry));

  LinesPieceSource._(this._pieces);

  /// The six pieces, in drawing order.
  final List<Piece<Color>> _pieces;

  /// Never: a random draw always has a piece to give.
  @override
  bool get isExhausted => false;

  /// One of the six pieces, each with the same chance (LIN-03). The pieces
  /// are immutable, so the one in the catalog is dealt as it is.
  @override
  Piece<Color> next(IRandomSource random) =>
      _pieces[random.nextInt(_pieces.length)];

  /// Returns a new source with copies of the catalog's pieces, as `IClonable`
  /// asks of every clonable part.
  @override
  LinesPieceSource clone() => LinesPieceSource._(
    List.unmodifiable([for (final piece in _pieces) piece.clone()]),
  );

  /// The six pieces, in drawing order.
  static List<Piece<Color>> _catalog(IGridGeometry geometry) {
    final origin = geometry.origin;
    final along = geometry.directions.first.step;
    final aside = geometry.directions.last.step;
    List<ICoord> line(int length) => [
      for (var i = 0, at = origin; i < length; i++, at = at + along) at,
    ];
    return List.unmodifiable([
      _piece(Color.red, [origin]),
      _piece(Color.orange, line(2)),
      _piece(Color.yellow, line(3)),
      _piece(Color.green, [origin, origin + along, origin + aside]),
      _piece(Color.blue, line(4)),
      _piece(Color.purple, line(5)),
    ]);
  }

  static Piece<Color> _piece(Color color, List<ICoord> cells) => Piece<Color>(
    ShapeComposite([for (final c in cells) ShapeCell(c)]),
    color,
  );
}
