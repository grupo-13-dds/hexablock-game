import '../../contracts/i_mergeable.dart';

/// A numbered Hexa Merge tile: a power of two, 2 or more.
///
/// Value Object pattern: immutable and compared by value. It is the type
/// argument that instantiates the bounded generic `IMergeable<T>` for this
/// variant. The assignment names `int` as Merge's cell, but Dart's `int`
/// cannot implement `IMergeable` or `IClonable`, so the tile wraps the number
/// and adds the power-of-two rule.
final class MergeTile implements IMergeable<MergeTile> {
  /// Creates the tile that shows [value], a power of two of at least 2.
  ///
  /// Throws [ArgumentError] when [value] is not a power of two of at least 2.
  MergeTile(this.value) {
    if (value < 2 || (value & (value - 1)) != 0) {
      throw ArgumentError.value(
        value,
        'value',
        'a tile is a power of two of at least 2',
      );
    }
  }

  /// The number on the tile.
  final int value;

  /// Returns a new tile with the same value.
  @override
  MergeTile clone() => MergeTile(value);

  @override
  bool canMergeWith(MergeTile other) => value == other.value;

  @override
  MergeTile mergeWith(MergeTile other) {
    if (!canMergeWith(other)) {
      throw ArgumentError.value(other, 'other', 'cannot merge with $this');
    }
    return MergeTile(value * 2);
  }

  @override
  bool operator ==(Object other) => other is MergeTile && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'MergeTile($value)';
}
