import 'package:application/i_use_case.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';

import 'featured_card_view.dart';
import 'featured_stat_view.dart';
import 'i_featured_card.dart';

/// The featured card of an endless game: its best score, kept on this
/// device, and the [extra] boxes `main` adds, such as Merge's goal.
///
/// It reads the game's progress through the load use case, as the game's
/// "Best" label does (APP-04), and takes the best of the stage without a
/// level.
final class HighScoreCard implements IFeaturedCard {
  /// Creates the card reading [_game]'s progress with [_load], saying
  /// [status] and showing the best score and then [extra].
  const HighScoreCard(
    this._load,
    this._game, {
    required this.status,
    this.extra = const [],
  });

  final IUseCase<GameId, Progress> _load;
  final GameId _game;

  /// The line above the game's name.
  final String status;

  /// The boxes shown after the best score.
  final List<FeaturedStatView> extra;

  @override
  Future<FeaturedCardView> read() async {
    final best = (await _load.execute(_game)).scoreFor(LevelId.none);
    return FeaturedCardView(
      status: status,
      stats: [
        FeaturedStatView(label: 'Best', value: '$best', record: true),
        ...extra,
      ],
    );
  }
}
