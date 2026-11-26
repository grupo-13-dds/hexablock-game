import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/star_brackets.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/piece_id.dart';

import '../../support/drawn_figure.dart';

/// A hexagon of radius 1, seven cells: (1,0) (2,0) / (0,1) (1,1) (2,1) /
/// (0,2) (1,2).
const String smallFigure = '''
- . .
. . .
. . -
''';

/// A straight piece of [length] cells along q, filled with [id].
Piece<PieceId> line(int id, int length) => Piece<PieceId>(
  ShapeComposite([for (var q = 0; q < length; q++) ShapeCell(HexCoord(q, 0))]),
  PieceId(id),
);

/// The small figure with four pieces offered in this order: a line of 3, a
/// line of 2 and two single cells. Minimum 4 moves, two stars lost over 6;
/// one star lost after 30 s, two after 60 s.
FitLevel smallLevel({String figure = smallFigure}) => FitLevel(
  id: LevelId('test-1'),
  figure: drawnCells(const HexGeometry(), figure),
  pieces: [line(0, 3), line(1, 2), line(2, 1), line(3, 1)],
  brackets: StarBrackets(
    minimumMoves: 4,
    secondMoveLimit: 6,
    firstTimeLimit: const Duration(seconds: 30),
    secondTimeLimit: const Duration(seconds: 60),
  ),
);

/// The four placements that solve [smallLevel], in order: the line of 3 on
/// the middle row (slot 0 is refilled with the fourth piece, a single cell),
/// the line of 2 on the top row, then the single cells of slots 2 and 0.
const List<FitPlacement> solution = [
  FitPlacement(0, HexCoord(0, 1)),
  FitPlacement(1, HexCoord(1, 0)),
  FitPlacement(2, HexCoord(0, 2)),
  FitPlacement(0, HexCoord(1, 2)),
];
