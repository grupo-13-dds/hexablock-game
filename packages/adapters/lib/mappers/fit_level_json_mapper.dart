import 'package:domain/engine/level_id.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/i_grid_geometry.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/fit/star_brackets.dart';

import 'i_level_json_mapper.dart';

/// Reads the `content` of a Fit level record into a [FitLevel], in the
/// format the team agreed (HANDOFF.md, section 3, Q-4).
///
/// Strategy pattern: Fit's [ILevelJsonMapper]. The figure and each piece
/// are lists of `[q, r]` cells, which [_geometry] turns into its own cells;
/// a piece's id is its position in the list; the time limits are whole
/// seconds. A level that breaks FIT-02 (the pieces must cover the figure
/// exactly, and the minimum moves must be at least one per piece) or the
/// star limits (FIT-13) is refused, so a broken file never starts a match.
final class FitLevelJsonMapper implements ILevelJsonMapper<FitLevel> {
  /// Creates the mapper that reads cells on the grid [_geometry] describes.
  const FitLevelJsonMapper(this._geometry);

  final IGridGeometry _geometry;

  @override
  FitLevel fromJson(LevelId id, Map<String, Object?> content) {
    final figure = _cells(content['figure'], 'figure');
    final pieceCells = switch (content['pieces']) {
      final List<Object?> pieces when pieces.isNotEmpty => [
        for (var index = 0; index < pieces.length; index++)
          _cells(pieces[index], 'piece $index'),
      ],
      _ => throw FormatException('"pieces" must be a non-empty list', content),
    };
    final covered = pieceCells.fold(0, (sum, cells) => sum + cells.length);
    if (covered != figure.length) {
      throw FormatException(
        'the pieces cover $covered cells but the figure has '
        '${figure.length} (FIT-02)',
      );
    }
    final brackets = _brackets(content['brackets'], pieceCells.length);
    return FitLevel(
      id: id,
      figure: figure,
      pieces: [
        for (var index = 0; index < pieceCells.length; index++)
          Piece<PieceId>(
            ShapeComposite([
              for (final cell in pieceCells[index]) ShapeCell(cell),
            ]),
            PieceId(index),
          ),
      ],
      brackets: brackets,
    );
  }

  /// The non-empty list of distinct cells [value] holds, named [what] in
  /// errors.
  List<ICoord> _cells(Object? value, String what) {
    if (value is! List<Object?> || value.isEmpty) {
      throw FormatException('"$what" must be a non-empty list of cells');
    }
    final cells = <ICoord>[];
    final seen = <ICoord>{};
    for (final item in value) {
      final cell = switch (item) {
        [final int q, final int r] => _geometry.cellAt(q, r),
        _ => throw FormatException('a cell of "$what" must be [q, r]', item),
      };
      if (!seen.add(cell)) {
        throw FormatException('"$what" holds the cell $item twice');
      }
      cells.add(cell);
    }
    return cells;
  }

  /// The star limits [value] holds, checked against the [pieces] count.
  StarBrackets _brackets(Object? value, int pieces) => switch (value) {
    {
      'minimumMoves': final int minimum,
      'secondMoveLimit': final int secondMoves,
      'firstTimeLimitSeconds': final int firstSeconds,
      'secondTimeLimitSeconds': final int secondSeconds,
    } =>
      _checkedBrackets(
        minimumMoves: minimum,
        secondMoveLimit: secondMoves,
        firstTimeLimitSeconds: firstSeconds,
        secondTimeLimitSeconds: secondSeconds,
        pieces: pieces,
      ),
    _ => throw FormatException('"brackets" needs four whole numbers', value),
  };

  /// The star limits, after checking them against the [pieces] count
  /// (FIT-02) and against each other (FIT-13).
  StarBrackets _checkedBrackets({
    required int minimumMoves,
    required int secondMoveLimit,
    required int firstTimeLimitSeconds,
    required int secondTimeLimitSeconds,
    required int pieces,
  }) {
    if (minimumMoves < pieces) {
      throw FormatException(
        'minimumMoves $minimumMoves is below the $pieces pieces (FIT-02)',
      );
    }
    if (secondMoveLimit < minimumMoves) {
      throw const FormatException('secondMoveLimit is below minimumMoves');
    }
    if (firstTimeLimitSeconds < 0 ||
        secondTimeLimitSeconds < firstTimeLimitSeconds) {
      throw const FormatException(
        'the time limits must be 0 or more, the second not below the first',
      );
    }
    return StarBrackets(
      minimumMoves: minimumMoves,
      secondMoveLimit: secondMoveLimit,
      firstTimeLimit: Duration(seconds: firstTimeLimitSeconds),
      secondTimeLimit: Duration(seconds: secondTimeLimitSeconds),
    );
  }
}
