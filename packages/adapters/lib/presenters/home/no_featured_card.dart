import 'featured_card_view.dart';
import 'i_featured_card.dart';

/// The card of a game that shows no stats: no status, no boxes.
///
/// Null Object pattern: the presenter falls back on it for a game `main`
/// gave no card, so it never checks for a missing one.
final class NoFeaturedCard implements IFeaturedCard {
  /// Creates the empty card.
  const NoFeaturedCard();

  @override
  Future<FeaturedCardView> read() async =>
      const FeaturedCardView(status: '', stats: []);
}
