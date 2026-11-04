import '../contracts/i_clonable.dart';
import '../geometry/hex_coord.dart';
import '../geometry/i_hex_shape_component.dart';
import 'hex_board.dart';
import 'i_board_builder.dart';

/// Builds a board from an outline and cells placed in code.
///
/// Builder pattern: a concrete builder.
final class ShapeBoardBuilder<TCell extends IClonable<TCell>>
    implements IBoardBuilder<TCell> {
  /// Creates a builder with no outline and no cells.
  ShapeBoardBuilder();

  IHexShapeComponent? _outline;
  final Map<HexCoord, TCell> _placed = {};

  @override
  ShapeBoardBuilder<TCell> withShape(IHexShapeComponent outline) {
    _outline = outline;
    return this;
  }

  @override
  ShapeBoardBuilder<TCell> place(HexCoord coord, TCell cell) {
    _placed[coord] = cell;
    return this;
  }

  @override
  HexBoard<TCell> build() {
    final outline = _outline;
    if (outline == null) {
      throw StateError('A board needs a shape: call withShape first.');
    }
    final board = HexBoard<TCell>(outline);
    _placed.forEach(board.place);
    return board;
  }
}
