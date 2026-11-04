import 'package:domain/board/hex_board.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/shape_outlines.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:domain/shared/weighted_piece_source.dart';
import 'package:domain/variants/merge/merge_config.dart';
import 'package:domain/variants/merge/merge_rules.dart';
import 'package:domain/variants/merge/merge_scoring.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';

/// A state on a hexagonal board of [radius] holding the given [tiles], by
/// their numbers.
MergeState<MergeTile> stateOf(
  Map<HexCoord, int> tiles, {
  int radius = 2,
  int seed = 1,
}) {
  final board = HexBoard<MergeTile>(ShapeOutlines.hexagon(radius));
  tiles.forEach((coord, value) => board.place(coord, MergeTile(value)));
  return MergeState<MergeTile>(board: board, random: SeededRandom(seed));
}

/// The rules of the assignment's game, except for the [target], with every
/// spawned tile being a 2.
MergeRules<MergeTile> rulesWithTarget([int target = 2048]) =>
    MergeRules<MergeTile>(
      MergeConfig.standard(target: MergeTile(target)),
      WeightedPieceSource<MergeTile>([(const MergeTile(2), 1)]),
      MergeScoring<MergeTile>((tile) => tile.value),
    );

/// The numbers on the board, by coordinate.
Map<HexCoord, int> numbersOn(HexBoard<MergeTile> board) => {
  for (final coord in board.outline.cells)
    if (board[coord] case final tile?) coord: tile.value,
};
