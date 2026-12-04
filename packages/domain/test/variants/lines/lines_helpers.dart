import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/board.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/hex_coord.dart';
import '../../support/test_shapes.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/shared/i_piece_source.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/shared/piece_tray.dart';
import 'package:domain/variants/lines/lines_turn.dart';
import '../../support/fake_repeating_piece_source.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_state.dart';

/// A one-cell piece, the only shape the deterministic tests deal.
const single = Piece<PieceColor>(ShapeCell(HexCoord(0, 0)), PieceColor.red);

/// A two-cell piece along the q axis.
final twoInLine = Piece<PieceColor>(
  ShapeComposite([ShapeCell(HexCoord(0, 0)), ShapeCell(HexCoord(1, 0))]),
  PieceColor.blue,
);

/// A state on a hexagon of [radius] with [filled] cells, [tray] pieces and
/// the slots in [usedSlots] already played. Its later trays come from
/// [pieces] (by default only single cells), drawn with [random] (by default
/// a generator seeded with 1).
LinesState stateWith({
  int radius = 2,
  List<HexCoord> filled = const [],
  List<Piece<PieceColor>>? tray,
  Set<int> usedSlots = const {},
  IPieceSource<Piece<PieceColor>>? pieces,
  IRandomSource? random,
  int streak = 0,
  LinesTurn lastTurn = const LinesTurn(),
}) {
  final board = Board<PieceColor>(
    TestShapes.hexagon(radius),
    const HexGeometry(),
  );
  for (final coord in filled) {
    board.place(coord, PieceColor.green);
  }
  return LinesState(
    board: board,
    tray: PieceTray(tray ?? [single, single, single], used: usedSlots),
    pieces: pieces ?? FakeRepeatingPieceSource(single),
    random: random ?? SeededRandom(1),
    streak: streak,
    lastTurn: lastTurn,
  );
}
