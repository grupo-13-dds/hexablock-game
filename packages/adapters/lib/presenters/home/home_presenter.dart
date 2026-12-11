import 'package:application/i_use_case.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';
import 'package:domain/shared/game_id.dart';

import 'featured_card_view.dart';
import 'home_view_model.dart';
import 'i_featured_card.dart';
import 'i_home_view.dart';
import 'no_featured_card.dart';

/// Shows which game the home screen features and what its card says, and
/// changes the featured game.
///
/// The featured game is the last one the player picked; it lives in the
/// app's settings, so it is still featured when the app opens again
/// (APP-01). Before the first pick it is the [fallback] game `main` gives,
/// the first of the home screen. It reads and saves the settings through the same use cases as
/// the settings screen, changing only the featured game. Each game's card
/// comes from the [IFeaturedCard] `main` gave for its id; a game with none
/// shows the [NoFeaturedCard]. A newly shown game's card first shows
/// loading, then its stats; the same game read again keeps its stats until
/// the new ones arrive; stats read for a game the player has left are
/// dropped.
final class HomePresenter {
  /// Creates the presenter that reads the settings with [_load], saves them
  /// with [_save], reads each game's card from [cards], features [fallback]
  /// until the player picks a game, and shows on [_view].
  HomePresenter(
    this._load,
    this._save,
    this._view, {
    required GameId fallback,
    Map<String, IFeaturedCard> cards = const {},
  }) : _fallback = fallback,
       _cards = cards;

  final IUseCase<CurrentSettingsRequest, AppSettings> _load;
  final IUseCase<AppSettings, AppSettings> _save;
  final IHomeView _view;
  final GameId _fallback;
  final Map<String, IFeaturedCard> _cards;

  /// The game shown last, so a late card of another game is dropped.
  String _shown = '';

  /// Shows the featured game kept in the settings, then its card.
  Future<void> refresh() async =>
      _show(await _load.execute(const CurrentSettingsRequest()));

  /// Features the game whose id is [game] and shows it once it is kept,
  /// then its card. If it cannot be kept, the screen goes on showing the
  /// game kept before, so the player sees the choice did not take; the
  /// failure itself is logged by the save's `LoggedUseCase`.
  Future<void> feature(String game) async {
    final settings = await _load.execute(const CurrentSettingsRequest());
    final AppSettings shown;
    try {
      shown = await _save.execute(
        settings.withFeatured(featured: GameId(game)),
      );
    } on Object {
      return _show(settings);
    }
    return _show(shown);
  }

  Future<void> _show(AppSettings settings) async {
    final game = settings.featured
        .fold(some: (picked) => picked, none: () => _fallback)
        .value;
    if (game != _shown) {
      _shown = game;
      _view.show(HomeViewModel(featured: game));
    }
    final FeaturedCardView card;
    try {
      card = await (_cards[game] ?? const NoFeaturedCard()).read();
    } on Object {
      return _showCard(game, const FeaturedCardView(status: '', stats: []));
    }
    _showCard(game, card);
  }

  /// Shows [card] for [game] unless the player has featured another since.
  void _showCard(String game, FeaturedCardView card) {
    if (game == _shown) _view.show(HomeViewModel(featured: game, card: card));
  }
}
