import 'package:domain/board/i_board_builder.dart';
import 'package:domain/board/layout_board_builder.dart';
import 'package:domain/board/shape_board_builder.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/shape_outlines.dart';
import 'package:test/test.dart';
import '../support/tag_cell.dart';

void main() {
  group('ShapeBoardBuilder', () {
    test('should_build_board_with_placed_cells_when_shape_is_set', () {
      // Arrange
      final IBoardBuilder<TagCell> builder = ShapeBoardBuilder<TagCell>()
          .withShape(ShapeOutlines.hexagon(1))
          .place(HexCoord.origin, const TagCell('a'));

      // Act
      final board = builder.build();

      // Assert
      expect(board.outline.size, 7);
      expect(board[HexCoord.origin], const TagCell('a'));
    });

    test('should_throw_state_error_when_built_without_shape', () {
      // Arrange
      final builder = ShapeBoardBuilder<TagCell>();

      // Act / Assert
      expect(builder.build, throwsStateError);
    });

    test('should_throw_argument_error_when_cell_is_outside_the_shape', () {
      // Arrange
      final builder = ShapeBoardBuilder<TagCell>()
          .withShape(ShapeOutlines.hexagon(1))
          .place(const HexCoord(5, 5), const TagCell('a'));

      // Act / Assert
      expect(builder.build, throwsArgumentError);
    });
  });

  group('LayoutBoardBuilder', () {
    test('should_parse_holes_empties_and_tokens_when_layout_is_read', () {
      // Arrange
      final builder = LayoutBoardBuilder<TagCell>(TagCell.new);
      const layout = '''
        - 2 .
        4 . -
      ''';

      // Act
      final board = builder.fromLayout(layout).build();

      // Assert
      expect(board.outline.size, 4);
      expect(board.contains(const HexCoord(0, 0)), isFalse);
      expect(board[const HexCoord(1, 0)], const TagCell('2'));
      expect(board.isEmpty(const HexCoord(2, 0)), isTrue);
      expect(board[const HexCoord(0, 1)], const TagCell('4'));
      expect(board.contains(const HexCoord(2, 1)), isFalse);
    });

    test('should_ignore_blank_lines_when_layout_has_them', () {
      // Arrange
      final builder = LayoutBoardBuilder<TagCell>(TagCell.new);

      // Act
      final board = builder.fromLayout('\n\n . . \n\n 1 . \n').build();

      // Assert
      expect(board.outline.size, 4);
      expect(board[const HexCoord(0, 1)], const TagCell('1'));
    });

    test('should_apply_placed_cells_after_layout_when_place_is_called', () {
      // Arrange
      final builder = LayoutBoardBuilder<TagCell>(
        TagCell.new,
      ).fromLayout('. .').place(const HexCoord(1, 0), const TagCell('7'));

      // Act
      final board = builder.build();

      // Assert
      expect(board[const HexCoord(1, 0)], const TagCell('7'));
    });

    test(
      'should_use_the_given_shape_when_with_shape_is_called_after_layout',
      () {
        // Arrange
        final builder = LayoutBoardBuilder<TagCell>(
          TagCell.new,
        ).fromLayout('. .').withShape(ShapeOutlines.hexagon(1));

        // Act
        final board = builder.build();

        // Assert
        expect(board.outline.size, 7);
      },
    );

    test('should_throw_state_error_when_built_without_layout_or_shape', () {
      // Arrange
      final builder = LayoutBoardBuilder<TagCell>(TagCell.new);

      // Act / Assert
      expect(builder.build, throwsStateError);
    });

    test('should_throw_argument_error_when_placed_cell_is_outside_layout', () {
      // Arrange
      final builder = LayoutBoardBuilder<TagCell>(
        TagCell.new,
      ).fromLayout('. .').place(const HexCoord(9, 9), const TagCell('1'));

      // Act / Assert
      expect(builder.build, throwsArgumentError);
    });

    test('should_replace_earlier_cells_when_from_layout_is_called_twice', () {
      // Arrange
      final builder = LayoutBoardBuilder<TagCell>(TagCell.new)
        ..fromLayout('1 2')
        ..fromLayout('. 3');

      // Act
      final board = builder.build();

      // Assert
      expect(board.cellCount, 1);
      expect(board[const HexCoord(0, 0)], isNull);
      expect(board[const HexCoord(1, 0)], const TagCell('3'));
    });

    test(
      'should_throw_when_with_shape_leaves_a_layout_cell_outside_the_outline',
      () {
        // Arrange: the layout places (2,0), the new outline lacks it.
        final builder = LayoutBoardBuilder<TagCell>(TagCell.new)
          ..fromLayout('1 2 3')
          ..withShape(ShapeOutlines.parallelogram(2, 1));

        // Act & Assert
        expect(builder.build, throwsArgumentError);
      },
    );

    test(
      'should_throw_when_with_shape_leaves_a_placed_cell_outside_the_outline',
      () {
        // Arrange: a cell placed by hand before the outline shrinks.
        final builder = LayoutBoardBuilder<TagCell>(TagCell.new)
          ..fromLayout('. . .')
          ..place(const HexCoord(2, 0), const TagCell('x'))
          ..withShape(ShapeOutlines.parallelogram(2, 1));

        // Act & Assert
        expect(builder.build, throwsArgumentError);
      },
    );
  });
}
