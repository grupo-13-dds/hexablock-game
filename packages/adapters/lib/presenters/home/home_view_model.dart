import 'featured_card_view.dart';

/// What the home screen shows: which game is in its big card, and what the
/// card says of it.
///
/// A presentation value: the game by its id's text, so the screen needs no
/// domain type; the [card] is loading until its stats are read.
final class HomeViewModel {
  /// Creates the view model featuring [featured], its [card] loading unless
  /// given.
  const HomeViewModel({
    required this.featured,
    this.card = const FeaturedCardView.loading(),
  });

  /// The id of the game in the big card.
  final String featured;

  /// The card's status and stats.
  final FeaturedCardView card;
}
