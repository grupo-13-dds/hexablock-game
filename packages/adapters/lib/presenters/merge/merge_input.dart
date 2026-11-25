/// What the player did on the Merge screen: swiped toward one of the
/// board's directions.
///
/// Made of the index the `MergeViewModel` gave the screen (its
/// `nearestTo`), so the screen names no domain type; `MergeInputMapper`
/// turns it into the move. Immutable.
final class MergeInput {
  /// Creates the input of a swipe toward the direction at [direction].
  const MergeInput(this.direction);

  /// The index, in the view model's directions, of the direction swiped.
  final int direction;
}
