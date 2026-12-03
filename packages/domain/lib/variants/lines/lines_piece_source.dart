import '../../contracts/i_random_source.dart';
import '../../geometry/i_coord.dart';
import '../../geometry/i_grid_geometry.dart';
import '../../geometry/shape_cell.dart';
import '../../geometry/shape_composite.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/piece.dart';
import 'piece_color.dart';

/// The pieces of Hexa Lines: ten shapes, every one equally likely, each in
/// any of the grid's turns (LIN-03).
///
/// Strategy pattern: a concrete [IPieceSource]. It owns the polyhex catalog
/// and draws from it itself: first the shape, one chance in ten, then its
/// turn, one chance per direction of the grid (six on the hex grid). The
/// shapes are built from the grid it is given (its origin, its first
/// direction and its last one) and turned with the domain's own rotation,
/// so it names no coordinate class: on a hexagonal grid they are the
/// assignment's polyhexes. It remembers nothing between draws: what comes
/// next is decided by the generator the state hands it, so the same seed
/// deals the same pieces (LIN-11).
final class LinesPieceSource implements IPieceSource<Piece<PieceColor>> {
  /// Creates the source with the catalog of Hexa Lines on [geometry]'s grid,
  /// turned in as many ways as the grid has directions.
  LinesPieceSource(IGridGeometry geometry)
    : this._(_catalog(geometry), geometry.directions.length);

  LinesPieceSource._(this._pieces, this._turns);

  /// The ten shapes, unturned, in drawing order.
  final List<Piece<PieceColor>> _pieces;

  /// How many turns a piece can come in: the grid's number of directions.
  final int _turns;

  /// Never: a random draw always has a piece to give.
  @override
  bool get isExhausted => false;

  /// One of the ten shapes, each with the same chance, in one of the grid's
  /// turns, each with the same chance (LIN-03): the shape is drawn first,
  /// then its turn. The pieces are immutable, so turning one gives a new
  /// piece and the catalog stays as it was.
  @override
  Piece<PieceColor> next(IRandomSource random) {
    final shape = _pieces[random.nextInt(_pieces.length)];
    return shape.rotated(random.nextInt(_turns));
  }

  /// Returns a new source with copies of the catalog's pieces, as `IClonable`
  /// asks of every clonable part.
  @override
  LinesPieceSource clone() => LinesPieceSource._(
    List.unmodifiable([for (final piece in _pieces) piece.clone()]),
    _turns,
  );

  /// The ten shapes, in drawing order: one cell, the lines of 2 to 5, the
  /// triangle, the bent line of 3, and the rhombus, arch and zigzag of 4.
  static List<Piece<PieceColor>> _catalog(IGridGeometry geometry) {
    final origin = geometry.origin;
    final along = geometry.directions.first.step;
    final aside = geometry.directions.last.step;
    List<ICoord> line(int length) => [
      for (var i = 0, at = origin; i < length; i++, at = at + along) at,
    ];
    final step = origin + along;
    final twoSteps = step + along;
    return List.unmodifiable([
      _piece(PieceColor.red, [origin]),
      _piece(PieceColor.orange, line(2)),
      _piece(PieceColor.yellow, line(3)),
      _piece(PieceColor.blue, line(4)),
      _piece(PieceColor.purple, line(5)),
      _piece(PieceColor.green, [origin, step, origin + aside]),
      _piece(PieceColor.green, [origin, step, step + aside]),
      _piece(PieceColor.blue, [origin, step, origin + aside, step + aside]),
      _piece(PieceColor.blue, [origin, step, twoSteps, twoSteps + aside]),
      _piece(PieceColor.blue, [origin, step, step + aside, twoSteps + aside]),
    ]);
  }

  static Piece<PieceColor> _piece(PieceColor color, List<ICoord> cells) =>
      Piece<PieceColor>(
        ShapeComposite([for (final c in cells) ShapeCell(c)]),
        color,
      );
}
