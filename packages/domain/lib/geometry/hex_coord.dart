import 'i_coord.dart';

/// One address on the hexagonal grid, in axial coordinates.
///
/// Value Object pattern: immutable, compared by value, so it can be a map key.
/// It is not a Flyweight: a coordinate is two integers, cheaper to create than
/// to look up in a shared pool. It is the hexagonal grid's [ICoord].
final class HexCoord implements ICoord {
  /// Creates the coordinate at column [q] and row [r].
  const HexCoord(this.q, this.r);

  /// The hexagonal coordinate with the components of [other]. This is the
  /// only place that reads a coordinate's components by position; code that
  /// draws a hexagonal board uses it to get a cell's column and row.
  ///
  /// Throws [ArgumentError] when [other] does not have exactly two
  /// components, that is when it comes from another kind of grid.
  factory HexCoord.from(ICoord other) {
    final parts = other.components;
    if (parts.length != 2) {
      throw ArgumentError.value(
        other,
        'other',
        'is not a coordinate of a hexagonal grid',
      );
    }
    return HexCoord(parts[0], parts[1]);
  }

  /// The origin of the grid.
  static const HexCoord origin = HexCoord(0, 0);

  /// The six unit steps to the adjacent cells.
  ///
  /// Rotating by one step maps `directions[i]` onto `directions[(i + 1) % 6]`.
  static const List<HexCoord> directions = [
    HexCoord(1, 0),
    HexCoord(1, -1),
    HexCoord(0, -1),
    HexCoord(-1, 0),
    HexCoord(-1, 1),
    HexCoord(0, 1),
  ];

  /// The column.
  final int q;

  /// The row.
  final int r;

  /// The third cube coordinate, so that `q + r + s == 0`.
  int get s => -q - r;

  @override
  List<int> get components => [q, r];

  /// The coordinate-wise sum.
  @override
  HexCoord operator +(ICoord other) {
    final hex = HexCoord.from(other);
    return HexCoord(q + hex.q, r + hex.r);
  }

  /// The coordinate-wise difference.
  @override
  HexCoord operator -(ICoord other) {
    final hex = HexCoord.from(other);
    return HexCoord(q - hex.q, r - hex.r);
  }

  /// Orders by column, then by row.
  @override
  int compareTo(ICoord other) {
    final hex = HexCoord.from(other);
    return q != hex.q ? q.compareTo(hex.q) : r.compareTo(hex.r);
  }

  /// This coordinate multiplied by [factor].
  HexCoord scaled(int factor) => HexCoord(q * factor, r * factor);

  /// The six adjacent coordinates, in the order of [directions].
  List<HexCoord> get neighbors =>
      List<HexCoord>.generate(6, (i) => this + directions[i]);

  /// The number of steps between this coordinate and [other].
  int distanceTo(HexCoord other) {
    final d = this - other;
    final a = d.q.abs();
    final b = d.r.abs();
    final c = d.s.abs();
    return a > b ? (a > c ? a : c) : (b > c ? b : c);
  }

  /// This coordinate turned around the origin by [steps] times 60 degrees.
  ///
  /// The turn follows the order of [directions]: one step sends
  /// `directions[i]` to `directions[i + 1]` (east to north-east). Drawn with
  /// rows going down the screen, as the play CLI does, a positive step turns
  /// counter-clockwise and a negative step turns clockwise, so a piece can be
  /// rotated either way. Six steps, in either direction, are the identity.
  @override
  HexCoord rotated(int steps) {
    var result = this;
    final count = ((steps % 6) + 6) % 6;
    for (var i = 0; i < count; i++) {
      result = HexCoord(result.q + result.r, -result.q);
    }
    return result;
  }

  @override
  bool operator ==(Object other) =>
      other is HexCoord && other.q == q && other.r == r;

  @override
  int get hashCode => Object.hash(q, r);

  @override
  String toString() => 'HexCoord($q, $r)';
}
