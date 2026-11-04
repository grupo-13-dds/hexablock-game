import '../../contracts/i_mergeable.dart';

/// A numbered Hexa Merge tile: a power of two, 2 or more.
///
/// Value Object pattern: immutable and compared by value. It is the type
/// argument that instantiates the bounded generic `IMergeable<T>` for this
/// variant (D-37).
final class MergeTile implements IMergeable<MergeTile> {
  /// Creates the tile that shows [value], a power of two of at least 2.
  const MergeTile(this.value)
    : assert(
        value >= 2 && (value & (value - 1)) == 0,
        'a tile is a power of two of at least 2',
      );

  /// The number on the tile.
  final int value;

  /// Returns this tile: it is immutable, so sharing it between boards is safe.
  @override
  MergeTile clone() => this;

  @override
  bool canMergeWith(MergeTile other) => value == other.value;

  @override
  MergeTile mergeWith(MergeTile other) => MergeTile(value * 2);

  @override
  bool operator ==(Object other) => other is MergeTile && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'MergeTile($value)';
}
