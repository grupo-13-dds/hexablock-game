import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/board.dart';
import 'package:domain/geometry/hex_coord.dart';
import '../../support/test_shapes.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/shared/weighted_piece_source.dart';
import 'package:domain/variants/merge/merge_rules.dart';
import 'package:domain/variants/merge/merge_scoring.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';

/// A state on a hexagonal board of [radius] holding the given [tiles], by
/// their numbers. Every spawned tile is a 2, placed with a generator seeded
/// by [seed].
MergeState<MergeTile> stateOf(
  Map<HexCoord, int> tiles, {
  int radius = 2,
  int seed = 1,
}) {
  final board = Board<MergeTile>(
    TestShapes.hexagon(radius),
    const HexGeometry(),
  );
  tiles.forEach((coord, value) => board.place(coord, MergeTile(value)));
  return MergeState<MergeTile>(
    board: board,
    pieces: WeightedPieceSource<MergeTile>({MergeTile(2): 1}),
    random: SeededRandom(seed),
  );
}

/// The rules of the assignment's game, except for the [target].
MergeRules<MergeTile> rulesWithTarget([int target = 2048]) =>
    MergeRules.standard(
      MergeScoring<MergeTile>((tile) => tile.value),
      HexDirection.values,
      target: target,
    );

/// The numbers on the board, by coordinate.
Map<ICoord, int> numbersOn(Board<MergeTile> board) => {
  for (final coord in board.outline.cells)
    if (!board.isEmpty(coord)) coord: board.at(coord).value,
};
