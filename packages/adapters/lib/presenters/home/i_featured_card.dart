import 'featured_card_view.dart';

/// Reads what the home screen's featured card says of one game.
///
/// Strategy pattern: `main` gives the home presenter one per game, so each
/// game shows its own stats (a best score, its levels and stars) and the
/// presenter never asks which game it is (AGENTS.md, rule 2).
abstract interface class IFeaturedCard {
  /// The card's status and stats, read through the game's use cases.
  Future<FeaturedCardView> read();
}
