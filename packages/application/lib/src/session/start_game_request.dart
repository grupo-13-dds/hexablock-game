/// The input of `StartGameUseCase`: which level to play and with which seed.
final class StartGameRequest {
  /// Creates the request. [levelId] is null for variants without levels; a
  /// null [seed] lets the use case draw one.
  const StartGameRequest({this.levelId, this.seed});

  /// The level to play, or null for variants without levels.
  final String? levelId;

  /// The seed of the match's randomness, to replay a match or test it.
  final int? seed;

  @override
  String toString() => 'StartGameRequest(levelId: $levelId, seed: $seed)';
}
