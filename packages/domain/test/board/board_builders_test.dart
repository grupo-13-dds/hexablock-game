import 'package:domain/board/i_board_builder.dart';
import 'package:domain/board/layout_board_builder.dart';
import 'package:domain/board/shape_board_builder.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/shape_outlines.dart';
import 'package:test/test.dart';

void main() {
  group('ShapeBoardBuilder', () {
    test('should_build_board_with_placed_cells_when_shape_is_set', () {
      // Arrange
      final IBoardBuilder<String> builder = ShapeBoardBuilder<String>()
          .withShape(ShapeOutlines.hexagon(1))
          .place(HexCoord.origin, 'a');

      // Act
      final board = builder.build();

      // Assert
      expect(board.outline.size, 7);
      expect(board[HexCoord.origin], 'a');
    });

    test('should_throw_state_error_when_built_without_shape', () {
      // Arrange
      final builder = ShapeBoardBuilder<String>();

      // Act / Assert
      expect(builder.build, throwsStateError);
    });

    test('should_throw_argument_error_when_cell_is_outside_the_shape', () {
      // Arrange
      final builder = ShapeBoardBuilder<String>()
          .withShape(ShapeOutlines.hexagon(1))
          .place(const HexCoord(5, 5), 'a');

      // Act / Assert
      expect(builder.build, throwsArgumentError);
    });
  });

  group('LayoutBoardBuilder', () {
    test('should_parse_holes_empties_and_tokens_when_layout_is_read', () {
      // Arrange
      final builder = LayoutBoardBuilder<int>(int.parse);
      const layout = '''
        - 2 .
        4 . -
      ''';

      // Act
      final board = builder.fromLayout(layout).build();

      // Assert
      expect(board.outline.size, 4);
      expect(board.contains(const HexCoord(0, 0)), isFalse);
      expect(board[const HexCoord(1, 0)], 2);
      expect(board.isEmpty(const HexCoord(2, 0)), isTrue);
      expect(board[const HexCoord(0, 1)], 4);
      expect(board.contains(const HexCoord(2, 1)), isFalse);
    });

    test('should_ignore_blank_lines_when_layout_has_them', () {
      // Arrange
      final builder = LayoutBoardBuilder<int>(int.parse);

      // Act
      final board = builder.fromLayout('\n\n . . \n\n 1 . \n').build();

      // Assert
      expect(board.outline.size, 4);
      expect(board[const HexCoord(0, 1)], 1);
    });

    test('should_apply_placed_cells_after_layout_when_place_is_called', () {
      // Arrange
      final builder = LayoutBoardBuilder<int>(
        int.parse,
      ).fromLayout('. .').place(const HexCoord(1, 0), 7);

      // Act
      final board = builder.build();

      // Assert
      expect(board[const HexCoord(1, 0)], 7);
    });

    test(
      'should_use_the_given_shape_when_with_shape_is_called_after_layout',
      () {
        // Arrange
        final builder = LayoutBoardBuilder<int>(
          int.parse,
        ).fromLayout('. .').withShape(ShapeOutlines.hexagon(1));

        // Act
        final board = builder.build();

        // Assert
        expect(board.outline.size, 7);
      },
    );

    test('should_throw_state_error_when_built_without_layout_or_shape', () {
      // Arrange
      final builder = LayoutBoardBuilder<int>(int.parse);

      // Act / Assert
      expect(builder.build, throwsStateError);
    });

    test('should_throw_argument_error_when_placed_cell_is_outside_layout', () {
      // Arrange
      final builder = LayoutBoardBuilder<int>(
        int.parse,
      ).fromLayout('. .').place(const HexCoord(9, 9), 1);

      // Act / Assert
      expect(builder.build, throwsArgumentError);
    });
  });
}
