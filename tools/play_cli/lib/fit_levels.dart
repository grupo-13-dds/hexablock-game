// TEMPORARY(cli): see docs/TEMPORARY.md
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/shared/level_id.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/star_brackets.dart';
import 'package:domain/variants/fit/piece_id.dart';

/// Two small Hexa Fit levels to try the variant in the terminal.
///
/// Test data, not the game's 15 levels (APP-05): their limits are made up so
/// that both stars and penalties are easy to see. Both figures are hexagons
/// (FIT-01). Some pieces come turned, so they must be rotated before they fit.
/// Temporary: removed with the rest of the play tool.
List<FitLevel> sampleFitLevels() => [
  FitLevel(
    id: LevelId('sample-1'),
    layout: '''
- . .
. . .
. . -
''',
    pieces: [_along(0, 3, _q), _along(1, 2, _r), _along(2, 2, _q)],
    brackets: StarBrackets(
      minimumMoves: 3,
      secondMoveLimit: 5,
      firstTimeLimit: const Duration(seconds: 30),
      secondTimeLimit: const Duration(seconds: 60),
    ),
  ),
  FitLevel(
    id: LevelId('sample-2'),
    layout: '''
- - . . .
- . . . .
. . . . .
. . . . -
. . . - -
''',
    pieces: [
      _along(0, 5, _q),
      _along(1, 4, _r),
      _along(2, 3, _q),
      _along(3, 4, _q),
      _along(4, 3, _r),
    ],
    brackets: StarBrackets(
      minimumMoves: 5,
      secondMoveLimit: 8,
      firstTimeLimit: const Duration(seconds: 60),
      secondTimeLimit: const Duration(seconds: 120),
    ),
  ),
];

const HexCoord _q = HexCoord(1, 0);
const HexCoord _r = HexCoord(0, 1);

/// A straight piece [id] of [length] cells from the origin along [step].
Piece<PieceId> _along(int id, int length, HexCoord step) => Piece<PieceId>(
  ShapeComposite([for (var i = 0; i < length; i++) ShapeCell(step.scaled(i))]),
  PieceId(id),
);
