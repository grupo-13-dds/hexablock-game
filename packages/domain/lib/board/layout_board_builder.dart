import '../contracts/i_clonable.dart';
import '../geometry/composite_shape.dart';
import '../geometry/hex_cell.dart';
import '../geometry/hex_coord.dart';
import '../geometry/i_hex_shape_component.dart';
import 'hex_board.dart';
import 'i_board_builder.dart';

/// Builds a board from a text layout.
///
/// Builder pattern: a concrete builder. The layout has one line per row `r`
/// and whitespace-separated tokens per column `q`. A token `-` is outside the
/// board, `.` is an empty cell and any other token is converted into a cell by
/// the injected function. Blank lines are ignored and each line is trimmed.
/// Reading a layout from a file belongs to the adapters, not the domain.
final class LayoutBoardBuilder<TCell extends IClonable<TCell>>
    implements IBoardBuilder<TCell> {
  /// Creates a builder that turns layout tokens into cells with [parseCell].
  LayoutBoardBuilder(this._parseCell);

  final TCell Function(String token) _parseCell;
  IHexShapeComponent? _outline;
  final Map<HexCoord, TCell> _placed = {};

  /// Reads [layout]: its non-hole tokens become the outline and its cell
  /// tokens the placed cells. Calling it again replaces the outline and the
  /// placed cells with the new layout's, so nothing of an earlier layout stays.
  LayoutBoardBuilder<TCell> fromLayout(String layout) {
    _placed.clear();
    final shape = <HexCell>[];
    var r = 0;
    for (final line in layout.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final tokens = trimmed.split(RegExp(r'\s+'));
      for (var q = 0; q < tokens.length; q++) {
        final token = tokens[q];
        if (token == '-') continue;
        final coord = HexCoord(q, r);
        shape.add(HexCell(coord));
        if (token != '.') _placed[coord] = _parseCell(token);
      }
      r++;
    }
    _outline = CompositeShape(shape);
    return this;
  }

  /// Replaces the outline, whatever the layout set. Placed cells that lie
  /// outside the new outline are dropped, so the board can still be built.
  @override
  LayoutBoardBuilder<TCell> withShape(IHexShapeComponent outline) {
    _outline = outline;
    _placed.removeWhere((coord, _) => !outline.contains(coord));
    return this;
  }

  @override
  LayoutBoardBuilder<TCell> place(HexCoord coord, TCell cell) {
    _placed[coord] = cell;
    return this;
  }

  @override
  HexBoard<TCell> build() {
    final outline = _outline;
    if (outline == null) {
      throw StateError('A board needs a layout or a shape.');
    }
    final board = HexBoard<TCell>(outline);
    _placed.forEach(board.place);
    return board;
  }
}
