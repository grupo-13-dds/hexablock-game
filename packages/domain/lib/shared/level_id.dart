/// The id of a level of a game.
///
/// Value Object: immutable and compared by value, so it can be a map key.
/// Special Case: [none] is the id of a match played outside any level (an
/// endless game), so a result always has a level id and no reader handles a
/// missing one.
final class LevelId {
  /// Creates the id of the level named [value].
  ///
  /// Throws [ArgumentError] when [value] is empty or only spaces: only [none]
  /// has no name.
  LevelId(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(
        value,
        'value',
        'must not be empty; use LevelId.none',
      );
    }
  }

  const LevelId._none() : value = '';

  /// The id of a match that belongs to no level.
  static const LevelId none = LevelId._none();

  /// The id as text; empty only for [none].
  final String value;

  @override
  bool operator ==(Object other) => other is LevelId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'LevelId($value)';
}
