import 'package:adapters/presenters/leaderboard/i_leaderboard_view.dart';
import 'package:adapters/presenters/leaderboard/leaderboard_presenter.dart';
import 'package:adapters/presenters/leaderboard/leaderboard_row_view.dart';
import 'package:adapters/presenters/leaderboard/leaderboard_view_model.dart';
import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import '../widgets/game_picker.dart';
import '../widgets/hex_icon_button.dart';
import '../widgets/neon_panel.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/player_avatar.dart';
import '../widgets/skeleton.dart';
import '../theme/effects_scope.dart';

/// The leaderboard screen: pick a game, and a level for a level-based
/// game, and see each player's position, username and best play, with the
/// signed-in player's row highlighted and repeated at the bottom (API-03).
///
/// Drawn as the approved design's `Ranking` board: the games are tabs
/// whose highlight slides to the one picked, the first three players stand
/// on a podium and the others follow in rows. A newly picked game's
/// ranking slides in from the side of the change. While a ranking is read,
/// a pulsing [Skeleton] shaped like the podium and the rows stands in. It
/// only draws what its presenter shows (it is the presenter's
/// [ILeaderboardView]), the presenter's messages included.
final class LeaderboardScreen extends StatefulWidget {
  /// Creates the screen whose rankings the presenter [presenterFor] builds
  /// reads.
  const LeaderboardScreen({
    super.key,
    required this.presenterFor,
    this.look = GameTheme.neonArcade,
  });

  /// The colors the screen is drawn in.
  final GameTheme look;

  /// Creates the presenter that shows the rankings on the view it is given;
  /// `main` builds it.
  final LeaderboardPresenter Function(ILeaderboardView view) presenterFor;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

final class _LeaderboardScreenState extends State<LeaderboardScreen>
    implements ILeaderboardView {
  late final LeaderboardPresenter _presenter = widget.presenterFor(this);

  /// The last view model the presenter showed; nothing until the first.
  LeaderboardViewModel _shown = LeaderboardViewModel(
    games: const [],
    game: 0,
    boards: const [],
    board: 0,
    rows: const [],
    busy: true,
    message: '',
  );

  /// Whether the game shown last came from the right of the one before,
  /// so its ranking slides in from the right.
  bool _fromRight = true;

  /// How far, in pixels, a new ranking starts from its place.
  static const double _slide = 28;

  /// The design's fast-start curve, `cubic-bezier(.1, .9, .25, 1)`.
  static const Curve _fastStart = Cubic(0.1, 0.9, 0.25, 1);

  /// The podium's places from left to right: second, first and third.
  static const List<int> _podiumOrder = [1, 0, 2];

  /// The height of each place's step, from the first down.
  static const List<double> _steps = [96, 66, 48];

  GameTheme get _look => widget.look;

  @override
  void initState() {
    super.initState();
    _presenter.open();
  }

  @override
  void show(LeaderboardViewModel viewModel) {
    if (!mounted) return;
    setState(() {
      if (viewModel.game != _shown.game) {
        _fromRight = viewModel.game > _shown.game;
      }
      _shown = viewModel;
    });
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final players = _shown.busy
        ? const <LeaderboardRowView>[]
        : _shown.rows.where((row) => row.isPlayer).toList();
    return PageScaffold(
      look: _look,
      title: Texts.of(context).leaderboard,
      subtitle: _shown.games.isEmpty
          ? ''
          : '${_shown.games[_shown.game]}, ${_shown.boards[_shown.board]}',
      end: HexIconButton(
        key: const Key('reload'),
        icon: Icon(Icons.refresh_rounded, color: _look.text),
        tooltip: Texts.of(context).reload,
        look: _look,
        onPressed: () {
          if (!_shown.busy) _presenter.chooseBoard(_shown.board);
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_shown.games.isNotEmpty) _tabs(),
          if (_shown.boards.length > 1) _boardPicker(),
          const SizedBox(height: 16),
          Expanded(
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 450),
                switchInCurve: _fastStart,
                layoutBuilder: (current, previous) =>
                    current ?? const SizedBox.shrink(),
                transitionBuilder: (child, animation) => AnimatedBuilder(
                  animation: animation,
                  child: child,
                  builder: (context, child) => Opacity(
                    opacity: 0.15 + 0.85 * animation.value,
                    child: Transform.translate(
                      offset: Offset(
                        (_fromRight ? _slide : -_slide) * (1 - animation.value),
                        0,
                      ),
                      child: child,
                    ),
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_shown.game),
                  child: Skeleton(
                    effects: _look.effects,
                    loading: _shown.busy,
                    shape: _skeletonShape(),
                    child: _ranking(),
                  ),
                ),
              ),
            ),
          ),
          for (final player in players) _playerCard(player),
        ],
      ),
    );
  }

  /// The games as tabs, the one shown highlighted.
  Widget _tabs() => NeonPanel(
    key: const Key('game'),
    look: _look,
    rim: _look.boardRim,
    radius: 18,
    padding: const EdgeInsets.all(5),
    child: SizedBox(
      height: 48,
      child: GamePicker(
        selected: _shown.game,
        color: _look.accent,
        choices: [
          for (var index = 0; index < _shown.games.length; index++) _tab(index),
        ],
      ),
    ),
  );

  Widget _tab(int index) {
    final selected = index == _shown.game;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        key: Key('game-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!_shown.busy && !selected) _presenter.chooseGame(index);
        },
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 350),
              style: TextStyle(
                fontFamily: GameTheme.displayFont,
                fontVariations: const [FontVariation.weight(600)],
                fontSize: 16,
                color: selected ? _look.text : _look.mutedText,
              ),
              child: Text(_shown.games[index]),
            ),
          ),
        ),
      ),
    );
  }

  /// The rankings of a level-based game: its levels to pick from.
  Widget _boardPicker() => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Align(
      alignment: Alignment.centerLeft,
      child: DropdownButton<int>(
        key: const Key('board'),
        value: _shown.board,
        dropdownColor: _look.card,
        underline: const SizedBox.shrink(),
        iconEnabledColor: _look.accent,
        style: TextStyle(
          fontFamily: GameTheme.displayFont,
          fontVariations: const [FontVariation.weight(600)],
          fontSize: 16,
          color: _look.text,
        ),
        items: [
          for (var index = 0; index < _shown.boards.length; index++)
            DropdownMenuItem(value: index, child: Text(_shown.boards[index])),
        ],
        onChanged: _shown.busy ? null : _chooseBoard,
      ),
    ),
  );

  /// The ranking shown: the podium and the rows, or why there are none.
  Widget _ranking() {
    if (_shown.message.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          _shown.message,
          key: const Key('leaderboard-message'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: _look.mutedText,
          ),
        ),
      );
    }
    final rows = _shown.rows;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        if (rows.isNotEmpty) _podium(rows.take(3).toList()),
        for (final row in rows.skip(3)) _row(row),
      ],
    );
  }

  /// The first three [leaders] on their steps: second, first, third.
  Widget _podium(List<LeaderboardRowView> leaders) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final place in _podiumOrder)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: place < leaders.length
                  ? _place(leaders[place], place)
                  : const SizedBox.shrink(),
            ),
          ),
      ],
    ),
  );

  /// [row] on the podium's step for [place], 0 for the first.
  Widget _place(LeaderboardRowView row, int place) {
    final medal = _look.medals[place];
    return Column(
      key: Key('row-${row.position}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerAvatar(
          username: row.username,
          width: place == 0 ? 76 : 62,
          color: medal,
          look: _look,
        ),
        const SizedBox(height: 8),
        Text(
          _nameOf(row),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: row.isPlayer ? _look.accent : _look.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          row.mark,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _figures(14, medal),
        ),
        const SizedBox(height: 4),
        _step(place, medal, row.position),
      ],
    );
  }

  /// The step for [place], in [medal], with [position] on it; it grows
  /// from the ground when the ranking shows.
  Widget _step(int place, Color medal, int position) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: still ? Duration.zero : const Duration(milliseconds: 600),
      curve: const Cubic(0.2, 1.1, 0.4, 1),
      builder: (context, grown, child) => Transform(
        alignment: Alignment.bottomCenter,
        transform: Matrix4.diagonal3Values(1, grown, 1),
        child: child,
      ),
      child: Container(
        height: _steps[place],
        padding: const EdgeInsets.only(top: 6),
        alignment: Alignment.topCenter,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(14),
            bottom: Radius.circular(6),
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(medal.withValues(alpha: 0.24), _look.board),
              _look.board,
            ],
          ),
          border: Border.all(color: medal.withValues(alpha: 0.7), width: 1.5),
          boxShadow: EffectsScope.glows(context, [
            BoxShadow(color: medal.withValues(alpha: 0.22), blurRadius: 10),
          ]),
        ),
        child: Text('$position', style: _figures(24, _look.text)),
      ),
    );
  }

  /// A row of the ranking below the podium.
  Widget _row(LeaderboardRowView row) => Padding(
    key: Key('row-${row.position}'),
    padding: const EdgeInsets.only(bottom: 8),
    child: _rowPanel(
      rim: row.isPlayer ? _look.accent.withValues(alpha: 0.7) : _look.boardRim,
      children: [
        SizedBox(
          width: 28,
          child: Text(
            '${row.position}',
            textAlign: TextAlign.center,
            style: _figures(18, _look.mutedText),
          ),
        ),
        const SizedBox(width: 12),
        PlayerAvatar(
          username: row.username,
          width: 32,
          color: _look.avatars[(row.position - 1) % _look.avatars.length],
          look: _look,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            _nameOf(row),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _look.text,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(row.mark, style: _figures(16, _look.text)),
      ],
    ),
  );

  /// The signed-in player's own row, kept in view under the ranking.
  Widget _playerCard(LeaderboardRowView row) => Padding(
    key: const Key('player-row'),
    padding: const EdgeInsets.only(top: 12),
    child: _rowPanel(
      height: 64,
      rim: _look.accent.withValues(alpha: 0.7),
      children: [
        SizedBox(
          width: 36,
          child: Text(
            '${row.position}',
            textAlign: TextAlign.center,
            style: _figures(20, _look.accent),
          ),
        ),
        const SizedBox(width: 12),
        PlayerAvatar(
          username: row.username,
          width: 36,
          color: _look.accent,
          look: _look,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                row.username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _look.text,
                ),
              ),
              Text(
                Texts.of(context).yourPlace,
                style: TextStyle(fontSize: 12, color: _look.mutedText),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(row.mark, style: _figures(17, _look.text)),
      ],
    ),
  );

  /// A rounded panel [height] tall with [children] in a row, its rim in
  /// [rim].
  Widget _rowPanel({
    required Color rim,
    required List<Widget> children,
    double height = 56,
  }) => SizedBox(
    height: height,
    child: NeonPanel(
      look: _look,
      rim: rim,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(children: children),
    ),
  );

  /// The blocks that stand in for the podium and the rows while a ranking
  /// is read.
  Widget _skeletonShape() => SingleChildScrollView(
    physics: const NeverScrollableScrollPhysics(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final place in _podiumOrder)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Skeleton.hex(_look.skeleton, width: place == 0 ? 76 : 62),
                      const SizedBox(height: 8),
                      Skeleton.block(_look.skeleton, width: 64, height: 12),
                      const SizedBox(height: 8),
                      Skeleton.block(_look.skeleton, width: 48, height: 14),
                      const SizedBox(height: 8),
                      Skeleton.block(
                        _look.skeleton,
                        height: _steps[place],
                        radius: 14,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        for (final width in const [90.0, 110.0, 70.0, 96.0])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _rowPanel(
              rim: _look.boardRim,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Skeleton.block(_look.skeleton, width: 22, height: 18),
                ),
                const SizedBox(width: 12),
                Skeleton.hex(_look.skeleton, width: 30),
                const SizedBox(width: 12),
                Skeleton.block(_look.skeleton, width: width, height: 15),
                const Spacer(),
                Skeleton.block(_look.skeleton, width: 62, height: 18),
              ],
            ),
          ),
      ],
    ),
  );

  /// [row]'s username, marked as the player's own when it is.
  String _nameOf(LeaderboardRowView row) =>
      row.isPlayer ? Texts.of(context).playerIsYou(row.username) : row.username;

  /// Scores and positions: the display font with tabular figures.
  static TextStyle _figures(double size, Color color) => TextStyle(
    fontFamily: GameTheme.displayFont,
    fontVariations: const [FontVariation.weight(700)],
    fontFeatures: const [FontFeature.tabularFigures()],
    fontSize: size,
    color: color,
  );

  void _chooseBoard(int? index) {
    if (index != null) _presenter.chooseBoard(index);
  }
}
