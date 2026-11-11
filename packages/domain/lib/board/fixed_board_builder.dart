import '../contracts/i_clonable.dart';
import '../geometry/hex_shape_composite.dart';
import '../geometry/hex_shape_cell.dart';
import '../geometry/hex_coord.dart';
import '../geometry/i_hex_shape.dart';
import 'hex_board.dart';
import 'i_board_builder.dart';

/// Builds a board from fixed sources: a text layout, not tied to any variant.
///
/// Builder pattern: a concrete builder, used for level figures such as Fit's.
/// The layout has one line per row `r` and whitespace-separated tokens per
/// column `q`. A token `-` is outside the board, `.` is an empty cell and any
/// other token is converted into a cell by the injected function. Blank lines
/// are ignored and each line is trimmed. Reading a layout from a file belongs
/// to the adapters, not the domain.
///
/// Like `StandardBoardBuilder`, it checks every placed coordinate against the
/// outline at once and gives each built board its own copies of the cells, so
/// a board never shares a cell with the builder or with another build.
final class FixedBoardBuilder<TCell extends IClonable<TCell>>
    implements IBoardBuilder<TCell> {
  /// Creates a builder that turns layout tokens into cells with [parseCell].
  FixedBoardBuilder(this._parseCell);

  final TCell Function(String token) _parseCell;
  IHexShape? _outline;
  final Map<HexCoord, TCell> _placed = {};

  /// Reads [layout]: its non-hole tokens become the outline and its cell
  /// tokens the placed cells. Calling it again replaces the outline and the
  /// placed cells with the new layout's, so nothing of an earlier layout stays.
  FixedBoardBuilder<TCell> fromLayout(String layout) {
    _placed.clear();
    final shape = <HexShapeCell>[];
    var r = 0;
    for (final line in layout.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final tokens = trimmed.split(RegExp(r'\s+'));
      for (var q = 0; q < tokens.length; q++) {
        final token = tokens[q];
        if (token == '-') continue;
        final coord = HexCoord(q, r);
        shape.add(HexShapeCell(coord));
        if (token != '.') _placed[coord] = _parseCell(token);
      }
      r++;
    }
    _outline = HexShapeComposite(shape);
    return this;
  }

  /// Puts [cell] at [coord] on the board being built, replacing any cell
  /// there.
  ///
  /// Throws [StateError] when no layout has been read, and [ArgumentError]
  /// when [coord] is outside the layout's outline.
  @override
  FixedBoardBuilder<TCell> place(HexCoord coord, TCell cell) {
    final outline = _outline;
    if (outline == null) {
      throw StateError('A board needs a layout.');
    }
    if (!outline.contains(coord)) {
      throw ArgumentError.value(coord, 'coord', 'is outside the outline');
    }
    _placed[coord] = cell;
    return this;
  }

  /// Returns a new board with a copy of every placed cell.
  ///
  /// Throws [StateError] when no layout has been read.
  @override
  HexBoard<TCell> build() {
    final outline = _outline;
    if (outline == null) {
      throw StateError('A board needs a layout.');
    }
    final board = HexBoard<TCell>(outline);
    _placed.forEach((coord, cell) => board.place(coord, cell.clone()));
    return board;
  }
}
