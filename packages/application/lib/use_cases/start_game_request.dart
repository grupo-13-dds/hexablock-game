/// What it takes to start a game: the [seed] the variant's factory makes the
/// match's generator from.
///
/// The same seed deals the same game (LIN-11, MRG-11); a variant with no
/// randomness (Fit) ignores it. The caller chooses it, so neither the use
/// case nor the domain reads randomness itself (AGENTS.md, hard rule 4): a
/// test passes a fixed seed, and the app's adapters draw one.
final class StartGameRequest {
  /// Creates the request for a match dealt from [seed].
  const StartGameRequest({required this.seed});

  /// The seed of the match's random generator.
  final int seed;
}
