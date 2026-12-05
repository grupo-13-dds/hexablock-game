import 'package:domain/engine/level_id.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/fit/star_brackets.dart';

/// A hexagon of radius 1, seven cells: (1,0) (2,0) / (0,1) (1,1) (2,1) /
/// (0,2) (1,2). The same figure the domain's Fit tests use.
const _figure = [
  HexCoord(1, 0),
  HexCoord(2, 0),
  HexCoord(0, 1),
  HexCoord(1, 1),
  HexCoord(2, 1),
  HexCoord(0, 2),
  HexCoord(1, 2),
];

/// A straight piece of [length] cells along q, filled with [id].
Piece<PieceId> _line(int id, int length) => Piece<PieceId>(
  ShapeComposite([for (var q = 0; q < length; q++) ShapeCell(HexCoord(q, 0))]),
  PieceId(id),
);

/// A small Fit level for the use-case tests: the figure above with a line
/// of 3, a line of 2 and two single cells, solved in four moves by
/// [testSolution].
FitLevel testLevel() => FitLevel(
  id: LevelId('application-test'),
  figure: _figure,
  pieces: [_line(0, 3), _line(1, 2), _line(2, 1), _line(3, 1)],
  brackets: StarBrackets(
    minimumMoves: 4,
    secondMoveLimit: 6,
    firstTimeLimit: const Duration(seconds: 30),
    secondTimeLimit: const Duration(seconds: 60),
  ),
);

/// The four placements that solve [testLevel], in order; every piece is
/// offered at once, each in its own slot (FIT-04).
const List<FitPlacement> testSolution = [
  FitPlacement(0, HexCoord(0, 1)),
  FitPlacement(1, HexCoord(1, 0)),
  FitPlacement(2, HexCoord(0, 2)),
  FitPlacement(3, HexCoord(1, 2)),
];
