import 'package:application/i_use_case.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';
import 'package:domain/shared/game_id.dart';

import 'home_view_model.dart';
import 'i_home_view.dart';

/// Shows which game the home screen features, and changes it.
///
/// The featured game is the last one the player picked; it lives in the
/// app's settings, so it is still featured when the app opens again
/// (APP-01). It reads and saves the settings through the same use cases as
/// the settings pop-up, changing only the featured game.
final class HomePresenter {
  /// Creates the presenter that reads the settings with [_load], saves them
  /// with [_save] and shows on [_view].
  HomePresenter(this._load, this._save, this._view);

  final IUseCase<CurrentSettingsRequest, AppSettings> _load;
  final IUseCase<AppSettings, AppSettings> _save;
  final IHomeView _view;

  /// Shows the featured game kept in the settings.
  Future<void> refresh() async =>
      _show(await _load.execute(const CurrentSettingsRequest()));

  /// Features the game whose id is [game] and shows it once it is kept. If
  /// it cannot be kept, the screen goes on showing the game kept before,
  /// so the player sees the choice did not take; the failure itself is
  /// logged by the save's `LoggedUseCase`.
  Future<void> feature(String game) async {
    final settings = await _load.execute(const CurrentSettingsRequest());
    try {
      _show(await _save.execute(settings.withFeatured(featured: GameId(game))));
    } on Object {
      _show(settings);
    }
  }

  void _show(AppSettings settings) =>
      _view.show(HomeViewModel(featured: settings.featured.value));
}
