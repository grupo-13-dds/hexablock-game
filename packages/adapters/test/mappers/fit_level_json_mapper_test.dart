import 'package:adapters/mappers/fit_level_json_mapper.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

const _mapper = FitLevelJsonMapper(HexGeometry());

final _id = LevelId('fit-01');

/// The agreed example level (HANDOFF.md, section 3): ten cells, three
/// pieces of 4, 5 and 1 cells.
Map<String, Object?> _content({
  List<Object?>? figure,
  List<Object?>? pieces,
  int minimumMoves = 3,
}) => {
  'figure':
      figure ??
      [
        [0, 0], [1, 0], [2, 0], [3, 0], //
        [0, 1], [1, 1], [2, 1], [3, 1], //
        [1, 2], [2, 2],
      ],
  'pieces':
      pieces ??
      [
        [
          [0, 0],
          [1, 0],
          [2, 0],
          [3, 0],
        ],
        [
          [0, 0],
          [1, 0],
          [2, 0],
          [1, 1],
          [2, 1],
        ],
        [
          [0, 0],
        ],
      ],
  'brackets': {
    'minimumMoves': minimumMoves,
    'secondMoveLimit': 5,
    'firstTimeLimitSeconds': 30,
    'secondTimeLimitSeconds': 60,
  },
};

void main() {
  group('FitLevelJsonMapper', () {
    test('should_read_the_figure_as_cells_when_a_level_is_mapped', () {
      // Rule: FIT-01.
      // Arrange
      final content = _content();

      // Act
      final level = _mapper.fromJson(_id, content);

      // Assert
      expect(
        [level.figure.length, level.figure.first, level.figure.last],
        [10, const HexCoord(0, 0), const HexCoord(2, 2)],
      );
    });

    test('should_number_each_piece_by_its_position_when_mapped', () {
      // Rule: FIT-03.
      // Arrange
      final content = _content();

      // Act
      final level = _mapper.fromJson(_id, content);

      // Assert
      expect(
        [
          for (final piece in level.pieces) [piece.fill, piece.footprint.size],
        ],
        [
          [const PieceId(0), 4],
          [const PieceId(1), 5],
          [const PieceId(2), 1],
        ],
      );
    });

    test('should_read_the_limits_with_whole_seconds_when_mapped', () {
      // Rule: FIT-13.
      // Arrange
      final content = _content();

      // Act
      final brackets = _mapper.fromJson(_id, content).brackets;

      // Assert
      expect(
        [
          brackets.minimumMoves,
          brackets.secondMoveLimit,
          brackets.firstTimeLimit,
          brackets.secondTimeLimit,
        ],
        [3, 5, const Duration(seconds: 30), const Duration(seconds: 60)],
      );
    });

    test('should_keep_the_level_id_when_mapped', () {
      // Arrange
      final content = _content();

      // Act
      final level = _mapper.fromJson(_id, content);

      // Assert
      expect(level.id, _id);
    });

    test('should_refuse_the_level_when_its_pieces_do_not_cover_the_figure', () {
      // Rule: FIT-02.
      // Arrange: the last single cell is missing.
      final content = _content(
        pieces: [
          [
            [0, 0],
            [1, 0],
            [2, 0],
            [3, 0],
          ],
          [
            [0, 0],
            [1, 0],
            [2, 0],
            [1, 1],
            [2, 1],
          ],
        ],
        minimumMoves: 2,
      );

      // Act
      void map() => _mapper.fromJson(_id, content);

      // Assert
      expect(map, throwsFormatException);
    });

    test('should_refuse_the_level_when_a_figure_cell_appears_twice', () {
      // Arrange
      final content = _content(
        figure: [
          [0, 0], [1, 0], [2, 0], [3, 0], [0, 1], //
          [1, 1], [2, 1], [3, 1], [1, 2], [1, 2],
        ],
      );

      // Act
      void map() => _mapper.fromJson(_id, content);

      // Assert
      expect(map, throwsFormatException);
    });

    test('should_refuse_the_level_when_minimum_moves_is_below_the_pieces', () {
      // Rule: FIT-02.
      // Arrange
      final content = _content(minimumMoves: 2);

      // Act
      void map() => _mapper.fromJson(_id, content);

      // Assert
      expect(map, throwsFormatException);
    });

    test('should_refuse_the_level_when_a_cell_is_not_two_numbers', () {
      // Arrange
      final content = _content(
        figure: [
          [0, 0, 0],
        ],
      );

      // Act
      void map() => _mapper.fromJson(_id, content);

      // Assert
      expect(map, throwsFormatException);
    });
  });
}
