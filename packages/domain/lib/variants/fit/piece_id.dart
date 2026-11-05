import '../../contracts/i_clonable.dart';

/// The fill of a Hexa Fit cell: which of the level's pieces covers it.
///
/// It is the `TCell` the generic engine is instantiated with for Fit (the
/// assignment's "PieceId"). Value Object pattern: two ids are equal when their
/// numbers are. It implements [IClonable] because the board's bound requires
/// it.
final class PieceId implements IClonable<PieceId> {
  /// Creates the id [value].
  const PieceId(this.value);

  /// The number of the piece within its level.
  final int value;

  @override
  PieceId clone() => PieceId(value);

  @override
  bool operator ==(Object other) => other is PieceId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'PieceId($value)';
}
