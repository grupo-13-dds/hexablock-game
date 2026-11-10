import 'package:domain/board/fixed_board_builder.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:test/test.dart';
import '../support/tag_cell.dart';

void main() {
  group('FixedBoardBuilder', () {
    test('should_parse_holes_empties_and_tokens_when_layout_is_read', () {
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(FakeTagCell.new);
      const layout = '''
        - 2 .
        4 . -
      ''';

      // Act
      final board = builder.fromLayout(layout).build();

      // Assert
      expect(board.outline.size, 4);
      expect(board.contains(const HexCoord(0, 0)), isFalse);
      expect(board[const HexCoord(1, 0)], const FakeTagCell('2'));
      expect(board.isEmpty(const HexCoord(2, 0)), isTrue);
      expect(board[const HexCoord(0, 1)], const FakeTagCell('4'));
      expect(board.contains(const HexCoord(2, 1)), isFalse);
    });

    test('should_ignore_blank_lines_when_layout_has_them', () {
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(FakeTagCell.new);

      // Act
      final board = builder.fromLayout('\n\n . . \n\n 1 . \n').build();

      // Assert
      expect(board.outline.size, 4);
      expect(board[const HexCoord(0, 1)], const FakeTagCell('1'));
    });

    test('should_apply_placed_cells_after_layout_when_place_is_called', () {
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(
        FakeTagCell.new,
      ).fromLayout('. .').place(const HexCoord(1, 0), const FakeTagCell('7'));

      // Act
      final board = builder.build();

      // Assert
      expect(board[const HexCoord(1, 0)], const FakeTagCell('7'));
    });

    test('should_throw_state_error_when_built_without_layout', () {
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(FakeTagCell.new);

      // Act / Assert
      expect(builder.build, throwsStateError);
    });

    test(
      'should_throw_argument_error_at_once_when_placed_cell_is_outside_layout',
      () {
        // Rule: PAT-02.
        // Arrange
        final builder = FixedBoardBuilder<FakeTagCell>(
          FakeTagCell.new,
        ).fromLayout('. .');

        // Act / Assert
        expect(
          () => builder.place(const HexCoord(9, 9), const FakeTagCell('1')),
          throwsArgumentError,
        );
      },
    );

    test(
      'should_throw_state_error_when_a_cell_is_placed_before_any_layout',
      () {
        // Rule: PAT-02.
        // Arrange
        final builder = FixedBoardBuilder<FakeTagCell>(FakeTagCell.new);

        // Act / Assert
        expect(
          () => builder.place(const HexCoord(0, 0), const FakeTagCell('1')),
          throwsStateError,
        );
      },
    );

    test('should_give_each_board_its_own_cells_when_built_twice', () {
      // Rule: PAT-04.
      // Arrange
      const placed = FakeTagCell('7');
      final builder = FixedBoardBuilder<FakeTagCell>(
        FakeTagCell.new,
      ).fromLayout('1 .').place(const HexCoord(1, 0), placed);

      // Act
      final first = builder.build();
      final second = builder.build();

      // Assert
      expect(identical(first[const HexCoord(1, 0)], placed), isFalse);
      expect(
        identical(first[const HexCoord(1, 0)], second[const HexCoord(1, 0)]),
        isFalse,
      );
      expect(
        identical(first[const HexCoord(0, 0)], second[const HexCoord(0, 0)]),
        isFalse,
      );
    });

    test('should_keep_the_next_build_unchanged_when_a_built_board_changes', () {
      // Rule: PAT-04.
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(
        FakeTagCell.new,
      ).fromLayout('1 .');
      final first = builder.build()
        ..place(const HexCoord(0, 0), const FakeTagCell('9'))
        ..place(const HexCoord(1, 0), const FakeTagCell('8'));

      // Act
      final second = builder.build();

      // Assert
      expect(first[const HexCoord(0, 0)], const FakeTagCell('9'));
      expect(second[const HexCoord(0, 0)], const FakeTagCell('1'));
      expect(second.isEmpty(const HexCoord(1, 0)), isTrue);
    });

    test('should_replace_earlier_cells_when_from_layout_is_called_twice', () {
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(FakeTagCell.new)
        ..fromLayout('1 2')
        ..fromLayout('. 3');

      // Act
      final board = builder.build();

      // Assert
      expect(board.cellCount, 1);
      expect(board[const HexCoord(0, 0)], isNull);
      expect(board[const HexCoord(1, 0)], const FakeTagCell('3'));
    });
  });
}
