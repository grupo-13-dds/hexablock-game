import 'featured_stat_view.dart';

/// What the home screen's featured card says of its game: a [status] line
/// and its [stats], or that they are still [loaded] from the device.
///
/// A presentation value. [FeaturedCardView.loading] stands for a card whose
/// stats are on their way, which the screen draws as skeleton blocks.
final class FeaturedCardView {
  /// Creates the card's [status] and [stats], read.
  const FeaturedCardView({required this.status, required this.stats})
    : loaded = true;

  /// A card whose stats are still being read.
  const FeaturedCardView.loading()
    : status = '',
      stats = const [],
      loaded = false;

  /// The line above the game's name, such as "Next: level 6".
  final String status;

  /// The stat boxes, in order.
  final List<FeaturedStatView> stats;

  /// Whether the stats were read; until then the screen shows skeletons.
  final bool loaded;
}
