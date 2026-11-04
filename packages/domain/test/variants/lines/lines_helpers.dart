import 'package:domain/board/hex_board.dart';
import 'package:domain/geometry/composite_shape.dart';
import 'package:domain/geometry/hex_cell.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/shape_outlines.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_state.dart';

/// A one-cell piece, the only shape the deterministic tests deal.
const single = Piece<Color>(HexCell(HexCoord(0, 0)), Color.red);

/// A two-cell piece along the q axis.
final twoInLine = Piece<Color>(
  CompositeShape([HexCell(HexCoord(0, 0)), HexCell(HexCoord(1, 0))]),
  Color.blue,
);

/// A state on a hexagon of [radius] with [filled] cells and [tray] pieces.
LinesState stateWith({
  int radius = 2,
  List<HexCoord> filled = const [],
  List<Piece<Color>?>? tray,
}) {
  final board = HexBoard<Color>(ShapeOutlines.hexagon(radius));
  for (final coord in filled) {
    board.place(coord, Color.green);
  }
  return LinesState(
    board: board,
    tray: tray ?? [single, single, single],
    random: SeededRandom(1),
  );
}
