import 'dart:math';

import 'package:adapters/presenters/levels/i_level_grid_view.dart';
import 'package:adapters/presenters/levels/level_grid_presenter.dart';
import 'package:adapters/presenters/levels/level_grid_view_model.dart';
import 'package:adapters/presenters/levels/level_view.dart';
import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import '../widgets/game_entrance.dart';
import '../widgets/match_scaffold.dart';
import '../widgets/neon_hex.dart';
import '../widgets/neon_panel.dart';
import '../widgets/star_rating.dart';
import '../theme/effects_scope.dart';

/// The level grid of a level-based game: every level with its number, its
/// best stars and a lock until it is unlocked (APP-02, FIT-16).
///
/// It only draws what its presenter shows (it is the presenter's
/// [ILevelGridView]). Tapping an unlocked level opens the screen
/// [levelScreen] builds; when the player comes back, the grid reads the
/// levels again, so a level just won shows its stars and unlocks the next.
///
/// Drawn as the approved design's `Niveles` board: the levels lie in a
/// honeycomb in the board's frame, the next level to beat lit in mint, the
/// locked ones grey with a lock, and the stars earned of every level shown
/// at the top right. It opens with the game screens' entrance.
///
/// The honeycomb holds at most fifteen levels. A game with more shows them
/// fifteen at a time, with two round arrows under the board: pressing one
/// slides the board to the fifteen before or after, and the arrow with no
/// page beyond it is greyed out. With fifteen levels or fewer no arrow
/// shows. The board shows the page of the next level to beat when it
/// opens, and slides to it when a level won moves it to another page.
final class LevelGridScreen extends StatefulWidget {
  /// Creates the grid titled [title], whose levels [presenterFor] reads and
  /// whose levels open as [levelScreen] builds them.
  const LevelGridScreen({
    super.key,
    this.look = GameTheme.neonArcade,
    required this.title,
    required this.presenterFor,
    required this.levelScreen,
  });

  /// The colors the screen is drawn in.
  final GameTheme look;

  /// The game's name, shown on top.
  final String title;

  /// Creates the presenter that shows the levels on the view it is given;
  /// `main` builds it.
  final LevelGridPresenter Function(ILevelGridView view) presenterFor;

  /// Builds the screen of [level], as the grid shows it. Its victory offers
  /// [nextLabel], which runs [onNext]: the next level, or back to this grid
  /// after the last.
  final Widget Function(LevelView level, String nextLabel, VoidCallback onNext)
  levelScreen;

  @override
  State<LevelGridScreen> createState() => _LevelGridScreenState();
}

final class _LevelGridScreenState extends State<LevelGridScreen>
    implements ILevelGridView {
  late final LevelGridPresenter _presenter = widget.presenterFor(this);

  /// The last view model the presenter showed; no levels until the first.
  LevelGridViewModel _shown = LevelGridViewModel(const []);

  /// Slides the honeycomb between its pages of levels. Replaced while no
  /// board uses it, so the board opens on the next level's page.
  PageController _pages = PageController();

  /// The page of levels on the board.
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _presenter.refresh();
  }

  @override
  void show(LevelGridViewModel viewModel) {
    if (!mounted) return;
    final next = _nextOf(viewModel.levels);
    final moved = next != _nextOf(_shown.levels);
    setState(() => _shown = viewModel);
    if (moved) _showPageOf(next);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// The index of the next level to beat, the one lit on the board: the
  /// first open level with no stars; -1 when every open level is won.
  static int _nextOf(List<LevelView> levels) =>
      levels.indexWhere((level) => level.unlocked && level.stars == 0);

  /// Shows the page holding the level at [index]: the board opens there, or
  /// slides there if it is already drawn. With every level won (-1), the
  /// board stays where it is.
  void _showPageOf(int index) {
    if (index < 0) return;
    final page = index ~/ _perPage;
    if (page == _page) return;
    if (_pages.hasClients) return _turnTo(page);
    _page = page;
    _pages.dispose();
    _pages = PageController(initialPage: page);
  }

  GameTheme get _look => widget.look;

  /// The honeycomb's width in the design, where a level is 92 pixels wide.
  static const double _designWidth = 358;

  /// The widest the honeycomb grows, so a tablet's levels stay a
  /// comfortable size.
  static const double _widest = 420;

  /// How many levels stand in a row of the honeycomb.
  static const int _perRow = 3;

  /// How many levels the honeycomb holds at a time.
  static const int _perPage = 15;

  /// How long the board takes to slide to another page.
  static const Duration _slide = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final levels = _shown.levels;
    final completed = levels.where((level) => level.stars > 0).length;
    final stars = levels.fold<int>(0, (sum, level) => sum + level.stars);
    return MatchScaffold(
      look: _look,
      title: widget.title,
      titleEnd: levels.isEmpty
          ? const SizedBox.shrink()
          : _starsTag(stars, levels.length * 3),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: max(0, constraints.maxHeight - 20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  Texts.of(context).chooseLevel,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: GameTheme.displayFont,
                    fontVariations: const [FontVariation.weight(700)],
                    fontSize: 26,
                    height: 1.15,
                    color: Colors.white,
                    shadows: EffectsScope.glows(context, [
                      Shadow(
                        color: _look.magenta.withValues(alpha: 0.32),
                        blurRadius: 12,
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  Texts.of(context).levelsCompleted(completed, levels.length),
                  key: const Key('completed'),
                  style: TextStyle(fontSize: 14, color: _look.mutedText),
                ),
                const SizedBox(height: 18),
                GameEntrance.board(
                  _honeycomb(
                    (constraints.maxWidth - 32).clamp(0, _widest).toDouble(),
                  ),
                ),
                if (_pageCount > 1) ...[const SizedBox(height: 14), _arrows()],
                const SizedBox(height: 18),
                NeonPanel(
                  look: _look,
                  rim: _look.boardRim,
                  radius: 16,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Text(
                    Texts.of(context).levelGridHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.45,
                      color: _look.mutedText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The stars earned of every level, out of [all], as a record-colored
  /// tag.
  Widget _starsTag(int earned, int all) => Container(
    key: const Key('total-stars'),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: _look.record.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _look.record.withValues(alpha: 0.5)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 17, color: _look.record),
        const SizedBox(width: 4),
        Text(
          '$earned/$all',
          style: TextStyle(
            fontFamily: GameTheme.displayFont,
            fontVariations: const [FontVariation.weight(700)],
            fontFeatures: const [FontFeature.tabularFigures()],
            fontSize: 15,
            color: _look.record,
          ),
        ),
      ],
    ),
  );

  /// How many pages of levels there are: one for fifteen or fewer.
  int get _pageCount =>
      max(1, (_shown.levels.length + _perPage - 1) ~/ _perPage);

  /// The levels laid as a honeycomb [width] wide in the board's frame,
  /// three to a row, every other row shifted half a level, as the
  /// `Niveles` board lays them. With more than one page, the board is as
  /// tall as a full page and slides from page to page.
  Widget _honeycomb(double width) {
    final levels = _shown.levels;
    final inner = max(0.0, width - GameTheme.framing);
    final scale = inner / _designWidth;
    final shownAtOnce = min(levels.length, _perPage);
    final rows = (shownAtOnce + _perRow - 1) ~/ _perRow;
    final current = _nextOf(levels);
    final tile = 92 * scale;
    final height = rows == 0
        ? 0.0
        : (14 + (rows - 1) * 88 + 16) * scale + NeonHex.heightOf(tile);
    Widget page(int number) => Stack(
      children: [
        for (
          var index = number * _perPage;
          index < min(levels.length, (number + 1) * _perPage);
          index++
        )
          Positioned(
            left:
                ((index % _perPage ~/ _perRow).isOdd ? 58 : 8) * scale +
                index % _perRow * 100 * scale,
            top: (14 + index % _perPage ~/ _perRow * 88) * scale,
            child: _tile(index, tile, scale, current: index == current),
          ),
      ],
    );
    return _look.framed(
      SizedBox(
        width: inner,
        height: height,
        child: _pageCount == 1
            ? page(0)
            : PageView.builder(
                controller: _pages,
                itemCount: _pageCount,
                onPageChanged: (number) => setState(() => _page = number),
                itemBuilder: (context, number) => page(number),
              ),
      ),
    );
  }

  /// The two round arrows under the board, each greyed out when no page
  /// lies beyond it.
  Widget _arrows() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _arrow(
        key: const Key('previous-levels'),
        icon: Icons.chevron_left_rounded,
        label: Texts.of(context).previousLevels,
        to: _page - 1,
      ),
      const SizedBox(width: 28),
      _arrow(
        key: const Key('next-levels'),
        icon: Icons.chevron_right_rounded,
        label: Texts.of(context).nextLevels,
        to: _page + 1,
      ),
    ],
  );

  /// A round arrow, named [label], that slides the board to page [to];
  /// greyed out, and doing nothing, when there is no such page.
  Widget _arrow({
    required Key key,
    required IconData icon,
    required String label,
    required int to,
  }) {
    final open = to >= 0 && to < _pageCount;
    return Semantics(
      label: label,
      button: true,
      enabled: open,
      excludeSemantics: true,
      child: GestureDetector(
        key: key,
        behavior: HitTestBehavior.opaque,
        onTap: open ? () => _turnTo(to) : null,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _look.board,
            border: Border.all(
              color: open ? _look.boardRim : _look.cellEdge,
              width: 1.5,
            ),
          ),
          child: Icon(
            icon,
            size: 30,
            color: open
                ? Colors.white
                : _look.mutedText.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }

  /// Slides the board to page [number]; a phone set to reduce motion jumps
  /// there.
  void _turnTo(int number) {
    if (MediaQuery.of(context).disableAnimations) {
      _pages.jumpToPage(number);
    } else {
      _pages.animateToPage(
        number,
        duration: _slide,
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// The level at [index], [width] wide, its type drawn at [scale]: a
  /// lock while locked, its number and best stars once open, lit in the
  /// look's accent when it is the [current] level, the next to beat.
  Widget _tile(int index, double width, double scale, {required bool current}) {
    final level = _shown.levels[index];
    final number = level.number;
    final String label;
    final Widget face;
    if (!level.unlocked) {
      final dim = _look.mutedText.withValues(alpha: 0.6);
      label = Texts.of(context).levelLocked(number);
      face = NeonHex(
        width: width,
        color: _look.emptyCell,
        look: _look,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock, size: 22 * scale, color: dim),
            Text('$number', style: _number(18 * scale, dim)),
          ],
        ),
      );
    } else {
      label = current
          ? Texts.of(context).levelNext(number)
          : Texts.of(context).levelWithStars(number, level.stars);
      face = NeonHex(
        width: width,
        color: current ? _look.accent : _look.buttonRim,
        look: _look,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$number', style: _number(28 * scale, Colors.white)),
            SizedBox(height: 2 * scale),
            StarRating.small(
              earned: level.stars,
              look: _look,
              size: 13 * scale,
            ),
          ],
        ),
      );
    }
    return Semantics(
      label: label,
      button: level.unlocked,
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('level-$number'),
        behavior: HitTestBehavior.opaque,
        onTap: level.unlocked ? () => _open(index) : null,
        child: face,
      ),
    );
  }

  /// A level's number at [size] in [color], with a dark shadow under it.
  static TextStyle _number(double size, Color color) => TextStyle(
    fontFamily: GameTheme.displayFont,
    fontVariations: const [FontVariation.weight(600)],
    fontSize: size,
    height: 1,
    color: color,
    shadows: const [Shadow(color: Color(0x99000000), offset: Offset(0, 2))],
  );

  /// Opens the level at [index]; its victory opens the next one, or comes
  /// back here after the last. The grid is read again on the way back.
  Future<void> _open(int index) async {
    final levels = _shown.levels;
    final hasNext = index + 1 < levels.length;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => widget.levelScreen(
          levels[index],
          hasNext ? Texts.of(context).nextLevel : Texts.of(context).levels,
          () {
            Navigator.of(context).pop();
            if (hasNext) _open(index + 1);
          },
        ),
      ),
    );
    await _presenter.refresh();
  }
}
