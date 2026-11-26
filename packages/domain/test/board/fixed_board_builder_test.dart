import 'package:domain/board/fixed_board_builder.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:test/test.dart';
import '../support/tag_cell.dart';

const _figure = [HexCoord(1, 0), HexCoord(2, 0), HexCoord(0, 1)];

void main() {
  group('FixedBoardBuilder', () {
    test('should_outline_exactly_the_given_cells_when_built', () {
      // Rule: FIT-01.
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        _figure,
      );

      // Act
      final board = builder.build();

      // Assert
      expect(
        [
          board.outline.size,
          board.contains(const HexCoord(1, 0)),
          board.contains(const HexCoord(0, 0)),
        ],
        [3, true, false],
      );
    });

    test('should_leave_every_cell_empty_when_nothing_is_placed', () {
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        _figure,
      );

      // Act
      final board = builder.build();

      // Assert
      expect(board.cellCount, 0);
    });

    test('should_refuse_the_figure_when_a_cell_is_given_twice', () {
      // Arrange
      const twice = [HexCoord(0, 0), HexCoord(1, 0), HexCoord(0, 0)];

      // Act
      FixedBoardBuilder<FakeTagCell> create() =>
          FixedBoardBuilder<FakeTagCell>(const HexGeometry(), twice);

      // Assert
      expect(create, throwsArgumentError);
    });

    test('should_apply_placed_cells_when_place_is_called', () {
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        _figure,
      ).place(const HexCoord(2, 0), const FakeTagCell('7'));

      // Act
      final board = builder.build();

      // Assert
      expect(board.at(const HexCoord(2, 0)), const FakeTagCell('7'));
    });

    test(
      'should_throw_argument_error_at_once_when_placed_cell_is_outside_figure',
      () {
        // Rule: PAT-02.
        // Arrange
        final builder = FixedBoardBuilder<FakeTagCell>(
          const HexGeometry(),
          _figure,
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
        _figure,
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
    });

    test('should_keep_the_next_build_unchanged_when_a_built_board_changes', () {
      // Rule: PAT-04.
      // Arrange
      final builder = FixedBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        _figure,
      ).place(const HexCoord(1, 0), const FakeTagCell('1'));
      final first = builder.build()
        ..place(const HexCoord(1, 0), const FakeTagCell('9'))
        ..place(const HexCoord(2, 0), const FakeTagCell('8'));

      // Act
      final second = builder.build();

      // Assert
      expect(first.at(const HexCoord(1, 0)), const FakeTagCell('9'));
      expect(second.at(const HexCoord(1, 0)), const FakeTagCell('1'));
      expect(second.isEmpty(const HexCoord(2, 0)), isTrue);
    });
  });
}
