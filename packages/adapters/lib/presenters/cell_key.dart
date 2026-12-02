import 'package:domain/geometry/i_coord.dart';

/// The name a screen gives one board cell: the cell's own coordinate.
///
/// Value Object pattern: two keys are equal when their coordinates are, so
/// a view model, an input and a motion name the same cell without agreeing
/// on any order of the board's cells. A screen only compares keys and sends
/// them back, and never names the domain type inside (ARC-05); the view-model
/// mappers and choreographers make keys from coordinates, and the input
/// mappers read the [coord] back. Immutable.
final class CellKey {
  /// Creates the key of the cell at [coord].
  const CellKey(this.coord);

  /// The cell's coordinate on the board, read by the input mappers.
  final ICoord coord;

  @override
  bool operator ==(Object other) => other is CellKey && other.coord == coord;

  @override
  int get hashCode => coord.hashCode;

  @override
  String toString() => 'CellKey($coord)';
}
