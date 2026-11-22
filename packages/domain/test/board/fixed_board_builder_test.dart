import 'package:domain/board/fixed_board_builder.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/i_axis.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/i_direction.dart';
import 'package:domain/geometry/i_grid_geometry.dart';
import 'package:test/test.dart';
import '../support/tag_cell.dart';

/// A geometry that reads every text position ten columns to the right.
final class _FakeShiftedGeometry implements IGridGeometry {
  const _FakeShiftedGeometry();

  @override
  List<IDirection> get directions => const HexGeometry().directions;

  @override
  List<IAxis> get axes => const HexGeometry().axes;

  @override
  ICoord get origin => const HexGeometry().origin;

  @override
  ICoord cellAt(int column, int row) => HexCoord(column + 10, row);

  @override
  List<ICoord> ring(ICoord center, int distance) =>
      const HexGeometry().ring(center, distance);
}

void main() {
  group('FixedBoardBuilder', () {
    test('should_parse_holes_empties_and_tokens_when_layout_is_read', () {
      // Arrange
      const layout = '''
        - 2 .
        4 . -
      ''';

      // Act
      final board = FixedBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        FakeTagCell.new,
        layout,
      ).build();

      // Assert
      expect(board.outline.size, 4);
      expect(board.contains(const HexCoord(0, 0)), isFalse);
      expect(board.at(const HexCoord(1, 0)), const FakeTagCell('2'));
      expect(board.isEmpty(const HexCoord(2, 0)), isTrue);
      expect(board.at(const HexCoord(0, 1)), const FakeTagCell('4'));
      expect(board.contains(const HexCoord(2, 1)), isFalse);
    });

    test('should_ignore_blank_lines_when_layout_has_them', () {
      // Arrange
      const layout = '\n\n . . \n\n 1 . \n';

      // Act
      final board = FixedBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        FakeTagCell.new,
        layout,
      ).build();

      // Assert
      expect(board.outline.size, 4);
      expect(board.at(const HexCoord(0, 1)), const FakeTagCell('1'));
    });

    test('should_ask_the_geometry_for_each_cell_when_layout_is_read', () {
      // Rule: PAT-02.
      // Arrange: a geometry that reads each position ten columns to the right.
      const layout = '1 .';

      // Act
      final board = FixedBoardBuilder<FakeTagCell>(
        const _FakeShiftedGeometry(),
        FakeTagCell.new,
        layout,
      ).build();

      // Assert: the reader holds no rule of its own about positions.
      expect(board.at(const HexCoord(10, 0)), const FakeTagCell('1'));
      expect(board.isEmpty(const HexCoord(11, 0)), isTrue);
      expect(board.contains(const HexCoord(0, 0)), isFalse);
    });

    test('should_apply_placed_cells_after_layout_when_place_is_called', () {
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        FakeTagCell.new,
        '. .',
      ).place(const HexCoord(1, 0), const FakeTagCell('7'));

      // Act
      final board = builder.build();

      // Assert
      expect(board.at(const HexCoord(1, 0)), const FakeTagCell('7'));
    });

    test(
      'should_throw_argument_error_at_once_when_placed_cell_is_outside_layout',
      () {
        // Rule: PAT-02.
        // Arrange
        final builder = FixedBoardBuilder<FakeTagCell>(
          const HexGeometry(),
          FakeTagCell.new,
          '. .',
        );

        // Act / Assert
        expect(
          () => builder.place(const HexCoord(9, 9), const FakeTagCell('1')),
          throwsArgumentError,
        );
      },
    );

    test('should_give_each_board_its_own_cells_when_built_twice', () {
      // Rule: PAT-04.
      // Arrange
      const placed = FakeTagCell('7');
      final builder = FixedBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        FakeTagCell.new,
        '1 .',
      ).place(const HexCoord(1, 0), placed);

      // Act
      final first = builder.build();
      final second = builder.build();

      // Assert
      expect(identical(first.at(const HexCoord(1, 0)), placed), isFalse);
      expect(
        identical(
          first.at(const HexCoord(1, 0)),
          second.at(const HexCoord(1, 0)),
        ),
        isFalse,
      );
      expect(
        identical(
          first.at(const HexCoord(0, 0)),
          second.at(const HexCoord(0, 0)),
        ),
        isFalse,
      );
    });

    test('should_keep_the_next_build_unchanged_when_a_built_board_changes', () {
      // Rule: PAT-04.
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        FakeTagCell.new,
        '1 .',
      );
      final first = builder.build()
        ..place(const HexCoord(0, 0), const FakeTagCell('9'))
        ..place(const HexCoord(1, 0), const FakeTagCell('8'));

      // Act
      final second = builder.build();

      // Assert
      expect(first.at(const HexCoord(0, 0)), const FakeTagCell('9'));
      expect(second.at(const HexCoord(0, 0)), const FakeTagCell('1'));
      expect(second.isEmpty(const HexCoord(1, 0)), isTrue);
    });
  });
}
