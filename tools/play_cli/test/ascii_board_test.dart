import 'package:domain/board/standard_board_builder.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:play_cli/ascii_board.dart';
import 'package:test/test.dart';

void main() {
  test('should_draw_numbered_rows_in_a_hex_grid_when_radius_is_one', () {
    final board = StandardBoardBuilder<Color>(radius: 1).build()
      ..place(const HexCoord(0, 0), Color.red)
      ..place(const HexCoord(1, -1), Color.green);

    final text = renderBoard<Color>(board, (c) => c.name[0].toUpperCase());

    expect(text.split('\n'), [
      'row 1 (1..2) |  . G',
      'row 2 (1..3) | . R .',
      'row 3 (1..2) |  . .',
    ]);
  });

  test('should_mark_the_anchor_when_the_footprint_covers_the_origin', () {
    final text = renderFootprint({HexCoord.origin, const HexCoord(1, 0)});

    expect(text, '  @ #');
  });

  test(
    'should_convert_row_and_position_both_ways_when_on_a_radius_4_board',
    () {
      final cells = StandardBoardBuilder<Color>(
        radius: 4,
      ).build().outline.cells;

      // Row 1 starts at q=0, row 5 (r=0) at q=-4, row 9 (r=4) at q=-4.
      expect(coordAt(cells, 1, 1), const HexCoord(0, -4));
      expect(coordAt(cells, 5, 1), const HexCoord(-4, 0));
      expect(coordAt(cells, 5, 9), const HexCoord(4, 0));
      expect(coordAt(cells, 9, 5), const HexCoord(0, 4));
      expect(positionOf(cells, const HexCoord(1, -3)), (2, 3));
      expect(positionOf(cells, const HexCoord(2, 3)), isNull);
    },
  );

  test('should_find_no_cell_when_row_or_position_is_out_of_range', () {
    final cells = StandardBoardBuilder<Color>(radius: 4).build().outline.cells;

    expect(coordAt(cells, 0, 1), isNull);
    expect(coordAt(cells, 10, 1), isNull);
    expect(coordAt(cells, 1, 6), isNull);
  });
}
