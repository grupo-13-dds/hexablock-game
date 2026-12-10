import 'package:adapters/presenters/home/home_presenter.dart';
import 'package:adapters/presenters/home/i_home_view.dart';
import 'package:adapters/presenters/music_track.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'audio/screen_music.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'theme/effects_scope.dart';
import 'theme/game_theme.dart';
import 'widgets/game_entry.dart';

/// The HexaBlock Suite app. It opens on the home screen, whose games,
/// buttons and settings screen `main` wired, playing the menus'
/// music.
final class HexaBlockApp extends StatelessWidget {
  /// Creates the app with the [games] it can play, the [comingSoon] titles
  /// of those still being built, the home screen's [homeTopActions],
  /// [homeNavActions] and [settings] screen, the presenter of its featured game
  /// ([homePresenterFor]), and the [music] of its screens, the home
  /// screen's being [menuTrack], all in [look] and in the language of
  /// [locale].
  const HexaBlockApp({
    super.key,
    this.look = GameTheme.neonArcade,
    required this.locale,
    required this.games,
    required this.settings,
    required this.homePresenterFor,
    required this.music,
    required this.menuTrack,
    this.comingSoon = const [],
    this.homeTopActions = const [],
    this.homeNavActions = const [],
  });

  /// The colors and display font of every screen.
  final GameTheme look;

  /// The language every screen speaks; the app redraws when it changes.
  final ValueListenable<Locale> locale;

  /// The games that can be played, in menu order.
  final List<GameEntry> games;

  /// Builds the settings screen the home screen's Settings entry opens.
  final WidgetBuilder settings;

  /// The presenter of the home screen's featured game.
  final HomePresenter Function(IHomeView view) homePresenterFor;

  /// Plays each screen's music while it is shown.
  final ScreenMusic music;

  /// The music of the menus.
  final MusicTrack menuTrack;

  /// The titles of the games not playable yet.
  final List<String> comingSoon;

  /// The home screen's buttons beside its name (the leaderboard).
  final List<Widget> homeTopActions;

  /// The home screen's bottom-bar entries before settings (the account).
  final List<Widget> homeNavActions;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: locale,
    builder: (context, shown, _) => _app(shown),
  );

  Widget _app(Locale shown) => MaterialApp(
    title: 'HexaBlock Suite',
    locale: shown,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: look.materialTheme(),
    // Large system text still grows, up to 1.3 times, so no screen's layout
    // breaks on a phone set to its largest text; every route sees whether
    // the visual effects are on.
    builder: (context, child) => EffectsScope(
      effects: look.effects,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: child ?? const SizedBox.shrink(),
      ),
    ),
    navigatorObservers: [music.routes],
    home: music.play(
      menuTrack,
      HomeScreen(
        look: look,
        presenterFor: homePresenterFor,
        games: games,
        settings: settings,
        comingSoon: comingSoon,
        topActions: homeTopActions,
        navActions: homeNavActions,
      ),
    ),
  );
}
