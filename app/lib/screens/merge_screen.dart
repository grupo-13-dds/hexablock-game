import 'dart:math';

import 'package:adapters/presenters/high_score/i_high_score_view.dart';
import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/i_board_motion.dart';
import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/i_undo_controls.dart';
import 'package:adapters/presenters/merge/merge_input.dart';
import 'package:adapters/presenters/merge/merge_view_model.dart';
import 'package:adapters/presenters/phase_view.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import '../theme/merge_palette.dart';
import '../widgets/board_motion_player.dart';
import '../widgets/board_painter.dart';
import '../widgets/cell_image_cache.dart';
import '../widgets/defeat_overlay.dart';
import '../widgets/elapsed_time.dart';
import '../widgets/game_entrance.dart';
import '../widgets/i_gesture_help.dart';
import '../widgets/match_end_overlay.dart';
import '../widgets/match_header.dart';
import '../widgets/match_scaffold.dart';
import '../widgets/no_gesture_help.dart';
import '../widgets/pause_on_leave.dart';
import '../widgets/pause_overlay.dart';
import '../widgets/pill_button.dart';
import '../widgets/score_count.dart';
import '../widgets/score_to_best.dart';
import '../widgets/victory_overlay.dart';

/// The Merge screen: the board with its numbered tiles, the score and
/// pause, drawn as the approved design's `Merge` board in a
/// [MatchScaffold]. A new game starts from the pause, the victory or the
/// defeat, never from a button beside the board, where a slip of the
/// finger would end the match.
///
/// It only draws what its presenter shows (it is the presenter's
/// [IMatchView]) and passes the player's swipes back to it through its
/// [IUndoControls], as a [MergeInput]; the presenter turns it into the
/// slide and the rules decide it (AGENTS.md, rule 9). A swipe plays the
/// direction its view model finds nearest to it, so the screen holds no
/// grid math. Undo and redo take back or replay the last slide (MRG-10),
/// with the same spawned tile. When the match ends, it shows the victory or
/// defeat pop-up its phase calls for over the board (APP-07). While the
/// match is played, [help] may show the swipes after a while without
/// input.
final class MergeScreen extends StatefulWidget {
  /// Creates the screen; [startMatch] starts each new match and
  /// [showBest] shows the game's best score.
  const MergeScreen({
    super.key,
    this.look = GameTheme.neonArcade,
    this.tiles = mergePalette,
    required this.startMatch,
    required this.showBest,
    this.help = const NoGestureHelp(),
  });

  /// The colors the screen draws with, given by `main`.
  final GameTheme look;

  /// The game's tile colors, from 2 upward, given by `main`.
  final List<Color> tiles;

  /// Starts a match shown on the view it is given and gives back its
  /// controls, undo and redo included; `main` builds it.
  final Future<IUndoControls<MergeInput>> Function(
    IMatchView<MergeViewModel> view,
  )
  startMatch;

  /// Reads the game's best score and shows it on the view it is given;
  /// `main` builds it (APP-04).
  final Future<void> Function(IHighScoreView view) showBest;

  /// The gesture help laid over the match, given by `main` with this
  /// game's gesture; none by default.
  final IGestureHelp help;

  @override
  State<MergeScreen> createState() => _MergeScreenState();
}

final class _MergeScreenState extends State<MergeScreen>
    with SingleTickerProviderStateMixin
    implements IMatchView<MergeViewModel>, IHighScoreView {
  /// Whether the phone asks for less motion, read before the first build.
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _images.pixelRatio = MediaQuery.devicePixelRatioOf(context);
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
  }

  /// The images the board's cells are copied from, each look drawn once.
  late final CellImageCache _images = CellImageCache(
    style: widget.look.cellStyle,
    effects: widget.look.effects,
  );

  /// Plays the board's motions, drawn over the board.
  late final BoardMotionPlayer _motion = BoardMotionPlayer(
    this,
    empty: widget.look.emptyCell,
    effects: widget.look.effects,
    texts: () => Texts.of(context),
    // A Merge swipe plays three beats (slide, merge, new tile), so each is
    // quicker than a placement's.
    // A phone set to reduce motion shows each change at once.
    length: _reduceMotion ? Duration.zero : const Duration(milliseconds: 150),
  );

  late Future<IUndoControls<MergeInput>> _match;

  /// The last view model the presenter showed; set before [_match]
  /// completes, because starting a match shows it.
  late MergeViewModel _shown;

  /// The phase last shown, so the end of a match opens its screen once.
  PhaseView _phase = PhaseView.busy;

  /// Marks the board's box, where the gesture help swipes.
  final GlobalKey _boardKey = GlobalKey();

  /// How many restarts are under way. While one is, a pause is sent even
  /// though the screen shows the old match paused or over: it waits for the
  /// deal, so it reaches the new match (see [_pause]).
  int _restartsUnderway = 0;

  /// How far the finger has moved since the swipe started, in pixels.
  Offset _swipe = Offset.zero;

  /// The shortest movement, in pixels, that counts as a swipe.
  static const double _minimumSwipe = 24;

  @override
  void initState() {
    super.initState();
    _match = widget.startMatch(this);
    _refreshBest();
  }

  /// The best score kept for the game.
  int _best = 0;

  @override
  void showBest(int score) {
    if (!mounted) return;
    setState(() => _best = score);
  }

  /// Reads the best score again. A best that cannot be read leaves the
  /// label as it was: it never stops the match.
  void _refreshBest() => widget.showBest(this).ignore();

  @override
  void dispose() {
    _motion.dispose();
    _images.dispose();
    super.dispose();
  }

  @override
  Future<void> play(IBoardMotion motion) => motion.playOn(_motion);

  @override
  bool get isOpen => mounted;

  @override
  void show(MergeViewModel viewModel) {
    if (!mounted) return;
    _motion.clear();
    final changed = viewModel.phase != _phase;
    setState(() {
      _shown = viewModel;
      _phase = viewModel.phase;
    });
    if (changed) _refreshBest();
  }

  /// The victory or defeat pop-up, over the board, while the match is over.
  /// A won match offers to keep playing it, or a new game (MRG-08).
  Widget _end(IUndoControls<MergeInput> controls) => MatchEndOverlay(
    phase: _shown.phase,
    victory: (_) => VictoryOverlay(
      look: widget.look,
      result: ScoreCount(score: _shown.score, best: _best, look: widget.look),
      title: Texts.of(context).youWin,
      actionLabel: Texts.of(context).keepPlaying,
      onAction: () => _keepPlaying(controls),
      extraActions: [
        PillButton(
          key: const Key('victory-new-game'),
          label: Texts.of(context).newGame,
          look: widget.look,
          height: 52,
          primary: false,
          onPressed: _newGame,
        ),
      ],
    ),
    defeat: (_) => DefeatOverlay(
      look: widget.look,
      result: ScoreToBest(score: _shown.score, best: _best, look: widget.look),
      onRetry: _newGame,
    ),
  );

  @override
  Widget build(BuildContext context) => MatchScaffold(
    look: widget.look,
    title: 'Hexa Merge',
    body: PauseOnLeave(
      onLeave: _pause,
      child: FutureBuilder(
        future: _match,
        builder: (context, snapshot) => switch (snapshot.data) {
          final controls? => _pausable(controls),
          null when snapshot.hasError => Center(
            child: Text(
              Texts.of(
                context,
              ).failure(Texts.of(context).matchNotStarted, '${snapshot.error}'),
            ),
          ),
          null => const Center(child: CircularProgressIndicator()),
        },
      ),
    ),
  );

  /// The match, with the pause pop-up over it while it is paused, and the
  /// victory or defeat pop-up once it is over.
  Widget _pausable(IUndoControls<MergeInput> controls) => Stack(
    children: [
      widget.help.over(
        _matchView(controls),
        active: _shown.phase == PhaseView.playing,
        // The swipes start and end on the board.
        board: _boardKey,
        start: _boardKey,
      ),
      Positioned.fill(child: _end(controls)),
      if (_shown.phase == PhaseView.paused)
        Positioned.fill(
          child: PauseOverlay(
            look: widget.look,
            onResume: () =>
                _guard((texts) => texts.matchNotResumed, controls.resume()),
            onRestart: _newGame,
            onMenu: () => Navigator.of(context).maybePop(),
          ),
        ),
    ],
  );

  Widget _matchView(IUndoControls<MergeInput> controls) => LayoutBuilder(
    builder: (context, constraints) {
      final bounds = BoardPainter.boundsOfCells(_shown.cells);
      // A screen too short for the frame draws no board rather than a
      // mirrored one.
      final scale = max(
        0.0,
        min(
          (constraints.maxWidth * BoardPainter.widthShare - GameTheme.framing) /
              bounds.width,
          (constraints.maxHeight * 0.55 - GameTheme.framing) / bounds.height,
        ),
      );
      // The board sits under the header, where it always was; the swipe
      // area is everything under the header, so a swipe below the board
      // slides too and a drag on a header button does not.
      return Column(
        children: [
          _header(controls),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (_) => _swipe = Offset.zero,
              onPanUpdate: (details) => _swipe += details.delta,
              onPanEnd: (_) => _slide(controls),
              child: Align(
                alignment: const Alignment(0, -0.4),
                child: GameEntrance.board(_board(scale, bounds)),
              ),
            ),
          ),
        ],
      );
    },
  );

  /// The board in its frame, with its numbered tiles.
  Widget _board(double scale, Rect bounds) => KeyedSubtree(
    key: const Key('board'),
    // The numbers are painted, so a screen reader hears them here.
    child: Semantics(
      label: Texts.of(context).tilesOnBoard(_shown.tiles.values.join(', ')),
      child: widget.look.framed(
        _motion.over(
          BoardPainter(
            cells: _shown.cells,
            fillOf: _fillOf,
            images: _images,
            labelOf: _labelOf,
            scale: scale,
            topLeft: bounds.topLeft,
          ),
          _colorOfTile,
          labelOf: (value) => '$value',
          // Marks the board's box, where the gesture help swipes.
          child: SizedBox.fromSize(key: _boardKey, size: bounds.size * scale),
        ),
      ),
    ),
  );

  /// The pause, undo and redo buttons, the best score, the time and the
  /// score, in the look.
  Widget _header(IUndoControls<MergeInput> controls) => MatchHeader(
    buttons: switch (_shown.phase) {
      PhaseView.playing => [
        MatchHeader.squareButton(
          key: const Key('pause'),
          icon: Icons.pause_rounded,
          tooltip: Texts.of(context).pause,
          look: widget.look,
          onPressed: () =>
              _guard((texts) => texts.matchNotPaused, controls.pause()),
        ),
        MatchHeader.squareButton(
          key: const Key('undo'),
          icon: Icons.undo_rounded,
          tooltip: Texts.of(context).undo,
          look: widget.look,
          onPressed: () =>
              _guard((texts) => texts.slideNotTakenBack, controls.undo()),
        ),
        MatchHeader.squareButton(
          key: const Key('redo'),
          icon: Icons.redo_rounded,
          tooltip: Texts.of(context).redo,
          look: widget.look,
          onPressed: () =>
              _guard((texts) => texts.slideNotPlayedAgain, controls.redo()),
        ),
      ],
      // Paused, over or not shown yet: the pop-up over the board holds the
      // buttons.
      _ => [const SizedBox(height: 52)],
    },
    corner: MatchHeader.bestAndTime(
      _best,
      widget.look.record,
      ElapsedTime(
        shown: _shown.elapsed,
        running: _shown.phase == PhaseView.playing,
        read: controls.elapsed,
        style: MatchHeader.figures.copyWith(
          fontSize: 15,
          color: widget.look.mutedText,
        ),
      ),
    ),
    headline: MatchHeader.score(_shown.score, widget.look),
  );

  /// The number of the tile on [cell], or nothing on an empty cell.
  String _labelOf(CellKey cell) => switch (_shown.tiles[cell]) {
    final value? => '$value',
    null => '',
  };

  Color _fillOf(CellKey cell) => switch (_shown.tiles[cell]) {
    final value? => _colorOfTile(value),
    null => widget.look.emptyCell,
  };

  /// The color of a tile showing [value].
  Color _colorOfTile(int value) {
    final colors = widget.tiles;
    return colors[(_log2(value) - 1) % colors.length];
  }

  /// The power of two [value] is: 1 for 2, 2 for 4, and so on.
  static int _log2(int value) => value.bitLength - 1;

  /// Plays the slide the finished swipe points to; a swipe shorter than
  /// [_minimumSwipe], or one made while the match is not running, plays
  /// nothing.
  void _slide(IUndoControls<MergeInput> controls) {
    if (_swipe.distance < _minimumSwipe) return;
    if (_shown.phase != PhaseView.playing) return;
    _guard(
      (texts) => texts.slideNotPlayed,
      controls.play(MergeInput(_shown.nearestTo(Point(_swipe.dx, _swipe.dy)))),
    );
  }

  /// Deals a new match in place of this one, which also replaces the kept
  /// match (the pause's restart, the victory's new game, the defeat's
  /// retry). If it fails, the player is told why and can try again from
  /// the same pop-up. Leaving the
  /// screen or the app while it is dealt pauses the new match (see
  /// [_pause]), so it reopens paused (LIN-13, MRG-13).
  void _newGame() {
    _restartsUnderway++;
    _match
        .then((controls) => controls.restart())
        .whenComplete(() => _restartsUnderway--)
        .then<void>(
          (_) {},
          onError: (Object error) =>
              _showFailure((texts) => texts.newGameNotStarted, error),
        );
  }

  /// The phases with nothing to pause.
  static const Set<PhaseView> _settled = {
    PhaseView.won,
    PhaseView.lost,
    PhaseView.paused,
  };

  /// Pauses the match when the player leaves or the app is hidden, so the
  /// kept match reopens paused (LIN-13, MRG-13). A match that never started
  /// has nothing to pause; a pause that fails is told to the player.
  ///
  /// A screen that shows its match won, lost or already paused asks for
  /// no pause: every match of a game shares one slot, and a screen closes
  /// a moment after the next one opens (Fit's "Next level"), so its pause
  /// would land on the newer match. A screen still opening its match does
  /// pause it once it is open, as before. While a restart is under way the
  /// pause is sent all the same: the match waits for the deal, so it pauses
  /// the new match, or keeps the old one as it was if the deal fails.
  void _pause() {
    if (_restartsUnderway == 0 && _settled.contains(_phase)) return;
    _match.then(
      (controls) => controls.pause().catchError(
        (Object error) => _showFailure((texts) => texts.matchNotPaused, error),
      ),
      onError: (Object _) {},
    );
  }

  /// Keeps playing the won match (MRG-08). A win whose move left no slide
  /// is final, so the match stays won: the player is told the game is over.
  /// A resume that fails says only that it failed.
  Future<void> _keepPlaying(IUndoControls<MergeInput> controls) async {
    final resumed = await _guard(
      (texts) => texts.matchNotGoingOn,
      controls.resume(),
    );
    if (!resumed || !mounted || _shown.phase != PhaseView.won) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: const Key('no-slide-left'),
        content: Text(Texts.of(context).noSlideLeft),
      ),
    );
  }

  /// Waits for [action], a call on the match's controls, and tells the player
  /// if it fails, so a failing save never ends as an unhandled error. Gives
  /// whether the action finished without failing.
  Future<bool> _guard(
    String Function(AppLocalizations texts) what,
    Future<Object?> action,
  ) => action.then<bool>(
    (_) => true,
    onError: (Object error) {
      _showFailure(what, error);
      return false;
    },
  );

  /// Tells the player that [what] failed, and why, while the screen shows.
  void _showFailure(
    String Function(AppLocalizations texts) what,
    Object error,
  ) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          Texts.of(context).failure(what(Texts.of(context)), '$error'),
        ),
      ),
    );
  }
}
