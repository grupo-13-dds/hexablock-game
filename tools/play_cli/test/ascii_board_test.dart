import 'package:domain/board/standard_board_builder.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:play_cli/ascii_board.dart';
import 'package:test/test.dart';

void main() {
  test('should_draw_known_cells_in_a_hex_grid_when_radius_is_one', () {
    final board = StandardBoardBuilder<Color>(radius: 1).build()
      ..place(const HexCoord(0, 0), Color.red)
      ..place(const HexCoord(1, -1), Color.green);

    final text = renderBoard<Color>(board, (c) => c.name[0].toUpperCase());

    expect(text.split('\n'), [
      'r=-1 q=0..1 |  . G',
      'r=0 q=-1..1 | . R .',
      'r=1 q=-1..0 |  . .',
    ]);
  });

  test('should_mark_the_anchor_when_the_footprint_covers_the_origin', () {
    final text = renderFootprint({HexCoord.origin, const HexCoord(1, 0)});

    expect(text, 'r=0 q=0..1 | @ #');
  });
}
