/// The limits that decide a Hexa Fit level's stars (FIT-13): how many moves
/// and how much time keep each star.
///
/// Immutable data a level holds and a screen can show in the level's
/// description. Reading the stars from them is `FitScoring`'s job.
final class StarBrackets {
  /// Creates the brackets. Going over [minimumMoves] loses one star and over
  /// [secondMoveLimit] two; taking longer than [firstTimeLimit] loses one star
  /// and longer than [secondTimeLimit] two.
  ///
  /// Throws [ArgumentError] when a second limit is below its first one.
  StarBrackets({
    required this.minimumMoves,
    required this.secondMoveLimit,
    required this.firstTimeLimit,
    required this.secondTimeLimit,
  }) {
    if (secondMoveLimit < minimumMoves) {
      throw ArgumentError.value(
        secondMoveLimit,
        'secondMoveLimit',
        'must not be below minimumMoves',
      );
    }
    if (secondTimeLimit < firstTimeLimit) {
      throw ArgumentError.value(
        secondTimeLimit,
        'secondTimeLimit',
        'must not be below firstTimeLimit',
      );
    }
  }

  /// The fewest moves that solve the level; going over it loses one star.
  final int minimumMoves;

  /// Going over this many moves loses two stars.
  final int secondMoveLimit;

  /// Taking longer than this loses one star.
  final Duration firstTimeLimit;

  /// Taking longer than this loses two stars.
  final Duration secondTimeLimit;
}
