/// What it takes to start a game: the [seed] of the match's random
/// generator.
///
/// The same seed deals the same game (LIN-11, MRG-11). The caller chooses
/// it, so the use case never reads randomness itself (AGENTS.md, hard rule
/// 4): a test passes a fixed seed, and the app will draw one through a port.
final class StartGameRequest {
  /// Creates the request for a match dealt from [seed].
  const StartGameRequest({required this.seed});

  /// The seed of the match's random generator.
  final int seed;
}
