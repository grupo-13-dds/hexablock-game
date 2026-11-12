import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/hexagon_board_builder.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:play_cli/ascii_board.dart';
import 'package:test/test.dart';

void main() {
  test('should_draw_numbered_rows_in_a_hex_grid_when_radius_is_one', () {
    // Arrange
    final board =
        HexagonBoardBuilder<Color>(const HexGeometry(), radius: 1).build()
          ..place(const HexCoord(0, 0), Color.red)
          ..place(const HexCoord(1, -1), Color.green);

    // Act
    final text = renderBoard<Color>(board, (c) => c.name[0].toUpperCase());

    // Assert
    expect(text.split('\n'), [
      'row 1 (1..2) |  . G',
      'row 2 (1..3) | . R .',
      'row 3 (1..2) |  . .',
    ]);
  });

  test('should_mark_the_anchor_when_the_footprint_covers_the_origin', () {
    // Arrange
    final footprint = {HexCoord.origin, const HexCoord(1, 0)};

    // Act
    final text = renderFootprint(footprint);

    // Assert
    expect(text, '  @ #');
  });

  test(
    'should_convert_row_and_position_both_ways_when_on_a_radius_4_board',
    () {
      // Arrange
      final cells = HexagonBoardBuilder<Color>(
        const HexGeometry(),
        radius: 4,
      ).build().outline.cells;

      // Act
      final fromRowAndPosition = [
        coordAt(cells, 1, 1),
        coordAt(cells, 5, 1),
        coordAt(cells, 5, 9),
        coordAt(cells, 9, 5),
      ];
      final fromCoord = [
        positionOf(cells, const HexCoord(1, -3)),
        positionOf(cells, const HexCoord(2, 3)),
      ];

      // Assert: row 1 starts at q=0, row 5 (r=0) at q=-4, row 9 (r=4) at q=-4.
      expect(fromRowAndPosition, [
        const HexCoord(0, -4),
        const HexCoord(-4, 0),
        const HexCoord(4, 0),
        const HexCoord(0, 4),
      ]);
      expect(fromCoord, [(2, 3), isNull]);
    },
  );

  test('should_find_no_cell_when_row_or_position_is_out_of_range', () {
    // Arrange
    final cells = HexagonBoardBuilder<Color>(
      const HexGeometry(),
      radius: 4,
    ).build().outline.cells;

    // Act
    final found = [
      coordAt(cells, 0, 1),
      coordAt(cells, 10, 1),
      coordAt(cells, 1, 6),
    ];

    // Assert
    expect(found, everyElement(isNull));
  });
}
