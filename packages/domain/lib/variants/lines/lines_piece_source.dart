import '../../contracts/i_random_source.dart';
import '../../geometry/i_coord.dart';
import '../../geometry/i_grid_geometry.dart';
import '../../geometry/shape_cell.dart';
import '../../geometry/shape_composite.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/piece.dart';
import '../../shared/weighted_piece_source.dart';
import 'color.dart';

/// The pieces of Hexa Lines and how likely each one is to be dealt.
///
/// Strategy pattern: a concrete [IPieceSource]. It owns the polyhex catalog
/// and its weights, and delegates the weighted draw to a
/// [WeightedPieceSource] (composition). The shapes are built from the grid
/// it is given (its origin, its first direction and its last one), so it
/// names no coordinate class: on a hexagonal grid they are the assignment's
/// polyhexes.
final class LinesPieceSource implements IPieceSource<Piece<Color>> {
  /// Creates the source with the catalog of Hexa Lines on [geometry]'s grid.
  LinesPieceSource(IGridGeometry geometry)
    : this._(WeightedPieceSource<Piece<Color>>(_catalog(geometry)));

  LinesPieceSource._(this._draw);

  final IPieceSource<Piece<Color>> _draw;

  @override
  bool get isExhausted => _draw.isExhausted;

  @override
  Piece<Color> next(IRandomSource random) => _draw.next(random);

  @override
  LinesPieceSource clone() => LinesPieceSource._(_draw.clone());

  /// Each piece and its weight, in drawing order.
  static Map<Piece<Color>, int> _catalog(IGridGeometry geometry) {
    final origin = geometry.origin;
    final along = geometry.directions.first.step;
    final aside = geometry.directions.last.step;
    List<ICoord> line(int length) => [
      for (var i = 0, at = origin; i < length; i++, at = at + along) at,
    ];
    return {
      _piece(Color.red, [origin]): 1,
      _piece(Color.orange, line(2)): 1,
      _piece(Color.yellow, line(3)): 1,
      _piece(Color.green, [origin, origin + along, origin + aside]): 1,
      _piece(Color.blue, line(4)): 1,
      _piece(Color.purple, line(5)): 1,
    };
  }

  static Piece<Color> _piece(Color color, List<ICoord> cells) => Piece<Color>(
    ShapeComposite([for (final c in cells) ShapeCell(c)]),
    color,
  );
}
