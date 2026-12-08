import 'package:application/i_use_case.dart';
import 'package:application/use_cases/level_entry.dart';
import 'package:domain/shared/game_id.dart';

import 'featured_card_view.dart';
import 'featured_stat_view.dart';
import 'i_featured_card.dart';
import 'no_featured_card.dart';

/// The featured card of a level-based game: the next level to play, how far
/// the player is, and the stars earned of all there are.
///
/// It reads the game's levels through the same use case as its level grid
/// (APP-02), so the next level is the first one unlocked and not yet won,
/// and the stars are the best kept per level (APP-09). A game with no
/// levels shows no stats.
final class LevelsCard implements IFeaturedCard {
  /// Creates the card reading [_game]'s levels with [_list], each level
  /// worth at most [maxStars].
  const LevelsCard(this._list, this._game, {required this.maxStars});

  final IUseCase<GameId, List<LevelEntry>> _list;
  final GameId _game;

  /// The most stars one level gives.
  final int maxStars;

  @override
  Future<FeaturedCardView> read() async {
    final levels = await _list.execute(_game);
    if (levels.isEmpty) return const NoFeaturedCard().read();
    final open = [
      for (final level in levels)
        if (level.unlocked && level.stars == 0) level.number,
    ];
    final stars = levels.fold(0, (sum, level) => sum + level.stars);
    final reached = open.isEmpty ? levels.length : open.first;
    return FeaturedCardView(
      status: open.isEmpty ? 'Every level won' : 'Next: level $reached',
      stats: [
        FeaturedStatView(label: 'Level', value: '$reached of ${levels.length}'),
        FeaturedStatView(
          label: 'Stars',
          value: '★ $stars/${levels.length * maxStars}',
          record: true,
        ),
      ],
    );
  }
}
