import 'dart:math';

import 'package:adapters/presenters/home/featured_card_view.dart';
import 'package:adapters/presenters/home/home_presenter.dart';
import 'package:adapters/presenters/home/home_view_model.dart';
import 'package:adapters/presenters/home/i_home_view.dart';
import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import '../widgets/cell_image_cache.dart';
import '../widgets/featured_game_card.dart';
import '../widgets/game_entry.dart';
import '../widgets/game_picker.dart';
import '../widgets/game_tile.dart';
import '../widgets/home_nav_bar.dart';
import '../widgets/i_cell_style.dart';
import '../widgets/neon_floor.dart';
import '../theme/effects_scope.dart';

/// The home screen: the suite's name, the featured game, the game picker
/// and the bottom bar (APP-01), drawn as the approved design's `Menu`
/// board.
///
/// The [IHomeView] of [HomePresenter]: the big card features the game the
/// player tapped last, kept in the settings, so it is still featured when
/// the app opens again, with a preview of its board; tapping another
/// game in the picker features it, the picker's highlight sliding to it and
/// the card's content sliding in from that side. Every game keeps its place:
/// no carousel. It opens no game by itself, so a new game needs a new entry
/// in `main` and no change here. The games still being built follow as
/// locked [comingSoon] tiles. `main` gives the [topActions] (the
/// leaderboard, beside the name) and the [navActions] (the account, in the
/// bottom bar between the games and the settings, which open the
/// [settings] screen, APP-10). A neon floor lies under it all.
final class HomeScreen extends StatefulWidget {
  /// Creates the menu of [games] in [look], featuring what [presenterFor]'s
  /// presenter shows, with [comingSoon] listed but locked, [topActions]
  /// beside the name, [navActions] in the bottom bar and its Settings entry
  /// opening [settings].
  const HomeScreen({
    super.key,
    required this.games,
    required this.settings,
    required this.presenterFor,
    this.look = GameTheme.neonArcade,
    this.comingSoon = const [],
    this.topActions = const [],
    this.navActions = const [],
  });

  /// The games that can be played, in menu order.
  final List<GameEntry> games;

  /// The titles of the games not playable yet.
  final List<String> comingSoon;

  /// The buttons beside the suite's name, already wired by `main`.
  final List<Widget> topActions;

  /// The bottom bar's entries between Games and Settings, already wired by
  /// `main`.
  final List<Widget> navActions;

  /// Builds the settings screen the Settings entry opens, wired by `main`.
  final WidgetBuilder settings;

  /// The presenter of the featured game, showing on the view it is given.
  final HomePresenter Function(IHomeView view) presenterFor;

  /// The colors and cell style the screen is drawn in.
  final GameTheme look;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

final class _HomeScreenState extends State<HomeScreen> implements IHomeView {
  late final HomePresenter _presenter = widget.presenterFor(this);

  /// The images the preview's cells are copied from, each look drawn once.
  late final CellImageCache _images = CellImageCache(
    style: widget.look.cellStyle,
    effects: widget.look.effects,
  );

  /// The id of the featured game: the first game until the settings are
  /// read.
  late String _featured = widget.games.first.id;

  /// Whether the last change of game came from the right, so the card's
  /// content slides in from that side.
  bool _fromRight = true;

  /// What the featured card says of its game: loading until it is read.
  FeaturedCardView _card = const FeaturedCardView.loading();

  /// The grey of a game still being built.
  static const Color _unbuilt = Color(0xFF8A80B5);

  /// The animation of the screens pushed over this one; none until the
  /// screen knows its route.
  Animation<double> _covered = kAlwaysDismissedAnimation;

  /// The language the card was last read in; empty before the first.
  String _language = '';

  /// Reads the card when the screen appears, and again when the app's
  /// language changes, so its texts follow it (APP-11), and listens for the
  /// screens pushed over this one.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _images.pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final language = Texts.of(context).localeName;
    if (language != _language) {
      _language = language;
      _presenter.refresh().ignore();
    }
    if (ModalRoute.of(context)?.secondaryAnimation case final covered?
        when covered != _covered) {
      _covered.removeStatusListener(_whenUncovered);
      _covered = covered..addStatusListener(_whenUncovered);
    }
  }

  @override
  void dispose() {
    _covered.removeStatusListener(_whenUncovered);
    _images.dispose();
    super.dispose();
  }

  /// Reads the card again each time a screen pushed over this one has
  /// closed: a game, where a best may have been made, or the account
  /// screen, where signing in brings the server's bests to the device. A
  /// read that fails is logged by its use case and shows the card without
  /// stats.
  void _whenUncovered(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted) {
      _presenter.refresh().ignore();
    }
  }

  @override
  void show(HomeViewModel viewModel) {
    if (!mounted) return;
    setState(() {
      if (viewModel.featured != _featured) {
        _fromRight = _indexOf(viewModel.featured) >= _indexOf(_featured);
      }
      _featured = viewModel.featured;
      _card = viewModel.card;
    });
  }

  /// Opens [game]; when the player comes back, its card is read again
  /// (see [_whenUncovered]), so a best just made shows at once.
  Future<void> _play(GameEntry game) => game.openFrom(context);

  /// The place in the menu of the game [id]; the first if none is [id].
  int _indexOf(String id) =>
      max(0, widget.games.indexWhere((game) => game.id == id));

  /// The featured game; the first one if the kept id names no game here.
  GameEntry get _featuredGame => widget.games[_indexOf(_featured)];

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final featured = _featuredGame;
    return look.onGround(
      Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: NeonFloor(look: look),
            ),
            Column(
              children: [
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                      child: Column(
                        children: [
                          _header(look),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 32, 0, 24),
                              child: ValueListenableBuilder<bool>(
                                valueListenable: look.effects,
                                builder: (context, _, _) => FeaturedGameCard(
                                  game: featured,
                                  look: look,
                                  images: _images,
                                  card: _card,
                                  fromRight: _fromRight,
                                  onPlay: () => _play(featured),
                                ),
                              ),
                            ),
                          ),
                          _picker(look, featured),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
                HomeNavBar(
                  look: look,
                  items: [
                    HomeNavBar.item(
                      key: const Key('games'),
                      icon: const Icon(Icons.hexagon_outlined),
                      label: Texts.of(context).games,
                      color: look.accent,
                      onTap: () {},
                    ),
                    ...widget.navActions,
                    HomeNavBar.item(
                      key: const Key('settings'),
                      icon: const Icon(Icons.settings),
                      label: Texts.of(context).settings,
                      color: look.mutedText,
                      onTap: () => Navigator.of(
                        context,
                      ).push(MaterialPageRoute<void>(builder: widget.settings)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The suite's logo and name, with the [HomeScreen.topActions] at the
  /// right.
  Widget _header(GameTheme look) => Row(
    children: [
      ValueListenableBuilder<bool>(
        valueListenable: look.effects,
        builder: (context, _, _) => CustomPaint(
          size: const Size.square(44),
          painter: _LogoPainter(look.cellStyle, [
            look.accent,
            look.linesPieces[5],
            look.linesPieces[0],
          ]),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          'HexaBlock Suite',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: GameTheme.displayFont,
            fontVariations: const [FontVariation.weight(700)],
            fontSize: 27,
            height: 1,
            color: Colors.white,
            shadows: EffectsScope.glows(context, [
              Shadow(
                color: look.linesPieces[5].withValues(alpha: 0.45),
                blurRadius: 14,
              ),
            ]),
          ),
        ),
      ),
      ...widget.topActions,
    ],
  );

  /// The picker of every game, the featured one highlighted, and the games
  /// still being built locked at its end.
  Widget _picker(GameTheme look, GameEntry featured) => GamePicker(
    selected: widget.games.indexOf(featured),
    color: featured.color,
    choices: [
      for (final game in widget.games)
        GameTile(
          key: Key('tile-${game.id}'),
          title: _short(game.title),
          emblem: game.emblem(40, look.cellStyle),
          look: look,
          onTap: () => _presenter.feature(game.id).ignore(),
        ),
      for (final title in widget.comingSoon)
        GameTile(
          key: Key('soon-$title'),
          title: _short(title),
          emblem: GameEntry.emblemOf(40, look.cellStyle, _unbuilt),
          look: look,
          onTap: () {},
          locked: true,
        ),
    ],
  );

  /// A game's name without the suite's "Hexa", as the picker shows it.
  static String _short(String title) =>
      title.startsWith('Hexa ') ? title.substring(5) : title;
}

/// Paints the suite's logo: three hexagons, one above two, each drawn in
/// the look's cell style in one of [_colors].
final class _LogoPainter extends CustomPainter {
  _LogoPainter(this._style, this._colors);

  final ICellStyle _style;
  final List<Color> _colors;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 4 / cos(pi / 6) * 0.98;
    final centers = [
      Offset(size.width / 2, radius),
      Offset(size.width / 4, size.height - radius),
      Offset(size.width * 3 / 4, size.height - radius),
    ];
    for (var i = 0; i < centers.length; i++) {
      final c = centers[i];
      _style.paintCell(
        canvas,
        Path()..addPolygon([
          for (var k = 0; k < 6; k++)
            c +
                Offset(
                  radius * cos(pi / 180 * (60 * k - 90)),
                  radius * sin(pi / 180 * (60 * k - 90)),
                ),
        ], true),
        _colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => true;
}
