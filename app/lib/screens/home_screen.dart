import 'package:adapters/presenters/home/home_presenter.dart';
import 'package:adapters/presenters/home/home_view_model.dart';
import 'package:adapters/presenters/home/i_home_view.dart';
import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import '../widgets/featured_game_card.dart';
import '../widgets/game_entry.dart';
import '../widgets/game_tile.dart';
import '../widgets/home_dock.dart';

/// The home screen: the suite's name, the featured game, the other games,
/// and the dock (APP-01).
///
/// The [IHomeView] of [HomePresenter]: the big card features the game the
/// player tapped last, kept in the settings, so it is still featured when
/// the app opens again, with a preview of its board; tapping another
/// game's tile features it. Every game keeps its tile and its place, the
/// featured one greyed: no carousel. It opens no game by itself, so a
/// new game needs a new entry in `main` and no change here. The games still
/// being built follow as greyed [comingSoon] tiles. The dock holds the
/// [actions] `main` gives it (the leaderboard and account buttons) and the
/// cogwheel that opens the [settings] pop-up (APP-10).
final class HomeScreen extends StatefulWidget {
  /// Creates the menu of [games] in [look], featuring what [presenterFor]'s
  /// presenter shows, with [comingSoon] listed but disabled, [actions] in
  /// the dock and the cogwheel opening [settings].
  const HomeScreen({
    super.key,
    required this.games,
    required this.settings,
    required this.presenterFor,
    this.look = GameTheme.neonArcade,
    this.comingSoon = const [],
    this.actions = const [],
  });

  /// The games that can be played, in menu order.
  final List<GameEntry> games;

  /// The titles of the games not playable yet.
  final List<String> comingSoon;

  /// The dock's buttons before settings, already wired by `main`.
  final List<Widget> actions;

  /// Builds the settings pop-up the cogwheel opens, wired by `main`.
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

  /// The id of the featured game: the first game until the settings are
  /// read.
  late String _featured = widget.games.first.id;

  /// The grey of a game still being built.
  static const Color _unbuilt = Color(0xFF6B6F8F);

  @override
  void initState() {
    super.initState();
    _presenter.refresh().ignore();
  }

  @override
  void show(HomeViewModel viewModel) {
    if (!mounted) return;
    setState(() => _featured = viewModel.featured);
  }

  /// The featured game; the first one if the kept id names no game here.
  GameEntry get _featuredGame => widget.games.firstWhere(
    (game) => game.id == _featured,
    orElse: () => widget.games.first,
  );

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final featured = _featuredGame;
    final text = Theme.of(context).textTheme;
    return look.onGround(
      Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Column(
              children: [
                Text(
                  'HexaBlock Suite',
                  style: const TextStyle()
                      .merge(text.headlineLarge)
                      .copyWith(
                        shadows: [Shadow(color: look.accent, blurRadius: 18)],
                      ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: FeaturedGameCard(game: featured, look: look),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final game in widget.games)
                      _cell(
                        GameTile(
                          key: Key('tile-${game.id}'),
                          title: game.title,
                          emblem: game.emblem(44, look.cellStyle),
                          look: look,
                          onTap: () => _presenter.feature(game.id).ignore(),
                          note: game.id == featured.id
                              ? 'Featured'
                              : 'Tap to feature',
                          dimmed: game.id == featured.id,
                        ),
                      ),
                    for (final title in widget.comingSoon)
                      _cell(
                        GameTile(
                          title: title,
                          emblem: GameEntry.emblemOf(
                            44,
                            look.cellStyle,
                            _unbuilt,
                          ),
                          look: look,
                          onTap: () {},
                          note: 'Coming soon',
                          dimmed: true,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                HomeDock(
                  look: look,
                  buttons: [
                    ...widget.actions,
                    IconButton(
                      key: const Key('settings'),
                      icon: const Icon(Icons.settings),
                      tooltip: 'Settings',
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: widget.settings,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// [tile] in an equal share of the row, with a gap on each side.
  Widget _cell(Widget tile) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: tile,
    ),
  );
}
