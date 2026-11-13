import '../../contracts/i_random_source.dart';
import '../../geometry/shape_composite.dart';
import '../../geometry/shape_cell.dart';
import '../../geometry/hex_coord.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/piece.dart';
import '../../shared/weighted_piece_source.dart';
import 'color.dart';

/// The pieces of Hexa Lines and how likely each one is to be dealt.
///
/// Strategy pattern: a concrete [IPieceSource]. It owns the polyhex catalog
/// and its weights, and delegates the weighted draw to a
/// [WeightedPieceSource] (composition).
final class LinesPieceSource implements IPieceSource<Piece<Color>> {
  /// Creates the source with the catalog of Hexa Lines.
  LinesPieceSource() : this._(WeightedPieceSource<Piece<Color>>(_catalog()));

  LinesPieceSource._(this._draw);

  final IPieceSource<Piece<Color>> _draw;

  @override
  bool get isExhausted => _draw.isExhausted;

  @override
  Piece<Color> next(IRandomSource random) => _draw.next(random);

  @override
  LinesPieceSource clone() => LinesPieceSource._(_draw.clone());

  /// Each piece and its weight, in drawing order.
  static Map<Piece<Color>, int> _catalog() => {
    _piece(Color.red, [const HexCoord(0, 0)]): 1,
    _piece(Color.orange, _line(2)): 1,
    _piece(Color.yellow, _line(3)): 1,
    _piece(Color.green, [
      const HexCoord(0, 0),
      const HexCoord(1, 0),
      const HexCoord(0, 1),
    ]): 1,
    _piece(Color.blue, _line(4)): 1,
    _piece(Color.purple, _line(5)): 1,
  };

  static List<HexCoord> _line(int length) => [
    for (var q = 0; q < length; q++) HexCoord(q, 0),
  ];

  static Piece<Color> _piece(Color color, List<HexCoord> cells) => Piece<Color>(
    ShapeComposite([for (final c in cells) ShapeCell(c)]),
    color,
  );
}
