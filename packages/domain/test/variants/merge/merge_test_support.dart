import 'package:domain/board/hex_board.dart';
import 'package:domain/geometry/hex_coord.dart';
import '../../support/test_shapes.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:domain/shared/weighted_piece_source.dart';
import 'package:domain/variants/merge/merge_rules.dart';
import 'package:domain/variants/merge/merge_scoring.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';

/// A state on a hexagonal board of [radius] holding the given [tiles], by
/// their numbers.
MergeState<MergeTile> stateOf(Map<HexCoord, int> tiles, {int radius = 2}) {
  final board = HexBoard<MergeTile>(TestShapes.hexagon(radius));
  tiles.forEach((coord, value) => board.place(coord, MergeTile(value)));
  return MergeState<MergeTile>(board: board);
}

/// The rules of the assignment's game, except for the [target], with every
/// spawned tile being a 2, placed with a generator seeded by [seed].
MergeRules<MergeTile> rulesWithTarget([int target = 2048, int seed = 1]) =>
    MergeRules.standard(
      WeightedPieceSource<MergeTile>([(MergeTile(2), 1)]),
      MergeScoring<MergeTile>((tile) => tile.value),
      SeededRandom(seed),
      target: MergeTile(target),
    );

/// The numbers on the board, by coordinate.
Map<HexCoord, int> numbersOn(HexBoard<MergeTile> board) => {
  for (final coord in board.outline.cells)
    if (board[coord] case final tile?) coord: tile.value,
};
