import 'package:domain/board/hex_board.dart';
import 'package:domain/geometry/hex_shape_composite.dart';
import 'package:domain/geometry/hex_shape_cell.dart';
import 'package:domain/geometry/hex_coord.dart';
import '../../support/test_shapes.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_state.dart';

/// A one-cell piece, the only shape the deterministic tests deal.
const single = Piece<Color>(HexShapeCell(HexCoord(0, 0)), Color.red);

/// A two-cell piece along the q axis.
final twoInLine = Piece<Color>(
  HexShapeComposite([
    HexShapeCell(HexCoord(0, 0)),
    HexShapeCell(HexCoord(1, 0)),
  ]),
  Color.blue,
);

/// A state on a hexagon of [radius] with [filled] cells and [tray] pieces.
LinesState stateWith({
  int radius = 2,
  List<HexCoord> filled = const [],
  List<Piece<Color>?>? tray,
}) {
  final board = HexBoard<Color>(TestShapes.hexagon(radius));
  for (final coord in filled) {
    board.place(coord, Color.green);
  }
  return LinesState(
    board: board,
    tray: tray ?? [single, single, single],
    random: SeededRandom(1),
  );
}
