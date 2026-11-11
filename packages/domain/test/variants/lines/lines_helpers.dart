import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/board.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/hex_coord.dart';
import '../../support/test_shapes.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_state.dart';

/// A one-cell piece, the only shape the deterministic tests deal.
const single = Piece<Color>(ShapeCell(HexCoord(0, 0)), Color.red);

/// A two-cell piece along the q axis.
final twoInLine = Piece<Color>(
  ShapeComposite([ShapeCell(HexCoord(0, 0)), ShapeCell(HexCoord(1, 0))]),
  Color.blue,
);

/// A state on a hexagon of [radius] with [filled] cells, [tray] pieces and
/// the slots in [usedSlots] already played.
LinesState stateWith({
  int radius = 2,
  List<HexCoord> filled = const [],
  List<Piece<Color>>? tray,
  Set<int> usedSlots = const {},
}) {
  final board = Board<Color>(TestShapes.hexagon(radius), const HexGeometry());
  for (final coord in filled) {
    board.place(coord, Color.green);
  }
  return LinesState(
    board: board,
    tray: tray ?? [single, single, single],
    usedSlots: usedSlots,
  );
}
