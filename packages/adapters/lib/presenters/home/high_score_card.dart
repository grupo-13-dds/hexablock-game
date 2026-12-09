import 'package:application/i_use_case.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';

import 'featured_card_view.dart';
import 'featured_stat_view.dart';
import 'i_featured_card.dart';
import 'i_featured_card_texts.dart';

/// The featured card of an endless game: its best score, kept on this
/// device, and the score the game aims for when it has one, such as
/// Merge's 2048.
///
/// It reads the game's progress through the load use case, as the game's
/// "Best" label does (APP-04), and takes the best of the stage without a
/// level. Its texts come from [IFeaturedCardTexts], in the player's
/// language (APP-11).
final class HighScoreCard implements IFeaturedCard {
  /// Creates the card reading [_game]'s progress with [_load], its texts
  /// from [_texts], showing the best score and then the [goal], if any.
  const HighScoreCard(
    this._load,
    this._game,
    this._texts, {
    this.goal = const Optional.none(),
  });

  final IUseCase<GameId, Progress> _load;
  final GameId _game;
  final IFeaturedCardTexts _texts;

  /// The score the game aims for, shown after the best; none for a game
  /// with no goal.
  final Optional<int> goal;

  @override
  Future<FeaturedCardView> read() async {
    final best = (await _load.execute(_game)).scoreFor(LevelId.none);
    return FeaturedCardView(
      status: _texts.endless,
      stats: [
        FeaturedStatView(label: _texts.best, value: '$best', record: true),
        ...goal.fold(
          some: (score) => [
            FeaturedStatView(label: _texts.goal, value: '$score'),
          ],
          none: () => const <FeaturedStatView>[],
        ),
      ],
    );
  }
}
