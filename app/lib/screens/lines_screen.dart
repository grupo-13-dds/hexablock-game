import 'dart:math';

import 'package:adapters/presenters/high_score/i_high_score_view.dart';
import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_view.dart';
import 'package:adapters/presenters/i_match_controls.dart';
import 'package:adapters/presenters/i_board_motion.dart';
import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/lines/lines_input.dart';
import 'package:adapters/presenters/lines/lines_view_model.dart';
import 'package:adapters/presenters/phase_view.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/texts.dart';
import '../widgets/board_fill.dart';
import '../widgets/board_motion_player.dart';
import '../widgets/board_painter.dart';
import '../widgets/cell_image_cache.dart';
import '../widgets/defeat_overlay.dart';
import '../widgets/draggable_piece.dart';
import '../widgets/elapsed_time.dart';
import '../widgets/game_entrance.dart';
import '../widgets/i_gesture_help.dart';
import '../widgets/match_end_overlay.dart';
import '../widgets/match_header.dart';
import '../widgets/match_scaffold.dart';
import '../widgets/neon_panel.dart';
import '../widgets/no_gesture_help.dart';
import '../widgets/pause_on_leave.dart';
import '../widgets/pause_overlay.dart';
import '../widgets/score_count.dart';
import '../widgets/score_to_best.dart';
import '../widgets/victory_overlay.dart';
import '../theme/game_theme.dart';
import '../theme/lines_palette.dart';
import '../theme/effects_scope.dart';

/// The Lines screen: the board, the tray, the score, the streak, pause and
/// a new game, drawn as the approved design's `Lines` board in a
/// [MatchScaffold].
///
/// It only draws what its presenter shows (it is the presenter's
/// [IMatchView]) and passes the player's actions back to it through its
/// [IMatchControls], as a [LinesInput] made of indexes; the presenter turns
/// it into the move and the rules decide it (AGENTS.md, rule 9). The player
/// drags a tray piece onto the board. When the match ends, it shows the
/// victory or defeat pop-up its phase calls for over the board (APP-07).
/// While the match is played, [help] may show the drag after a while
/// without input.
final class LinesScreen extends StatefulWidget {
  /// Creates the screen; [startMatch] starts each new match and
  /// [showBest] shows the game's best score.
  const LinesScreen({
    super.key,
    this.look = GameTheme.neonArcade,
    this.pieces = linesPalette,
    required this.startMatch,
    required this.showBest,
    this.help = const NoGestureHelp(),
  });

  /// The colors the screen draws with, given by `main`.
  final GameTheme look;

  /// The game's piece colors, in LIN-03's order, given by `main`.
  final List<Color> pieces;

  /// The gesture help laid over the match, given by `main` with this
  /// game's gesture; none by default.
  final IGestureHelp help;

  /// Starts a match shown on the view it is given and gives back its
  /// controls; `main` builds it.
  final Future<IMatchControls<LinesInput>> Function(
    IMatchView<LinesViewModel> view,
  )
  startMatch;

  /// Reads the game's best score and shows it on the view it is given;
  /// `main` builds it (APP-04).
  final Future<void> Function(IHighScoreView view) showBest;

  @override
  State<LinesScreen> createState() => _LinesScreenState();
}

final class _LinesScreenState extends State<LinesScreen>
    with TickerProviderStateMixin
    implements IMatchView<LinesViewModel>, IHighScoreView {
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
    // A phone set to reduce motion shows each change at once.
    length: _reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
  );

  /// How long the board takes to fill when the match is lost.
  static const Duration _fillLength = Duration(milliseconds: 1200);

  /// Runs the losing fill, from 0 (the board as it was) to 1 (every row
  /// filled); the defeat pop-up waits for it to end.
  late final AnimationController _fill =
      AnimationController(vsync: this, duration: _fillLength)
        ..addStatusListener((_) {
          if (mounted) setState(() {});
        })
        ..addListener(() => _filledRows.value = _rows.filledRows(_fill.value));

  /// How many rows the losing fill has filled, counted from the bottom. The
  /// board repaints when it changes, once a row, not on every frame.
  final ValueNotifier<int> _filledRows = ValueNotifier(0);

  /// The board's rows, found when the match is lost.
  BoardFill _rows = const BoardFill.none();

  /// Whether this screen showed the current match being played, so a match
  /// lost under the player's eyes fills, and a kept match that reopens lost
  /// shows full at once.
  bool _played = false;

  late Future<IMatchControls<LinesInput>> _match;

  /// The last view model the presenter showed; set before [_match]
  /// completes, because starting a match shows it.
  late LinesViewModel _shown;

  /// The phase last shown, so the end of a match opens its screen once.
  PhaseView _phase = PhaseView.busy;

  /// How many restarts are under way. While one is, a pause is sent even
  /// though the screen shows the old match paused or over: it waits for the
  /// deal, so it reaches the new match (see [_pause]).
  int _restartsUnderway = 0;

  final GlobalKey _boardKey = GlobalKey();

  /// Marks the tray, where the gesture help's drag starts.
  final GlobalKey _trayKey = GlobalKey();

  /// The tray slots whose piece was dropped on the board and is being
  /// played: they show empty at once, not only once the move's motions are
  /// over, and come back if the move is refused.
  final Set<int> _placing = {};

  /// The color a view model names by its index in [LinesScreen.pieces],
  /// which keep LIN-03's order: red, orange, yellow, green, blue, purple.
  Color _colorOf(int fill) {
    final colors = widget.pieces;
    return colors[fill % colors.length];
  }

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
    _fill.dispose();
    _filledRows.dispose();
    super.dispose();
  }

  @override
  Future<void> play(IBoardMotion motion) => motion.playOn(_motion);

  @override
  bool get isOpen => mounted;

  @override
  void show(LinesViewModel viewModel) {
    if (!mounted) return;
    _motion.clear();
    final changed = viewModel.phase != _phase;
    setState(() {
      _shown = viewModel;
      _phase = viewModel.phase;
    });
    if (changed) _fillFor(viewModel);
    if (changed) _refreshBest();
  }

  /// Starts the losing fill when [viewModel] shows the match lost, and
  /// clears it otherwise. A match lost while played fills row by row, then
  /// shows its pop-up; a kept match reopened lost, or a phone set to reduce
  /// motion, shows the board full and the pop-up at once.
  void _fillFor(LinesViewModel viewModel) {
    switch (viewModel.phase) {
      case PhaseView.lost:
        _rows = BoardFill(viewModel.cells);
        if (_played && !_reduceMotion) {
          _fill.forward(from: 0);
        } else {
          _fill.value = 1;
        }
        _played = false;
      case PhaseView.playing:
        _played = true;
        _fill.value = 0;
      case PhaseView.busy || PhaseView.paused || PhaseView.won:
        _fill.value = 0;
    }
  }

  /// The victory or defeat pop-up, over the board, while the match is over.
  Widget _end() => MatchEndOverlay(
    phase: _shown.phase,
    victory: (_) => VictoryOverlay(
      look: widget.look,
      result: ScoreCount(score: _shown.score, best: _best, look: widget.look),
      title: Texts.of(context).youWin,
      actionLabel: Texts.of(context).newGame,
      onAction: _newGame,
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
    title: 'Hexa Lines',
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
  Widget _pausable(IMatchControls<LinesInput> controls) => Stack(
    children: [
      widget.help.over(
        _matchView(controls),
        active: _shown.phase == PhaseView.playing,
        board: _boardKey,
        start: _trayKey,
      ),
      // A lost match shows its pop-up once the board has filled.
      if (!_fill.isAnimating) Positioned.fill(child: _end()),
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

  Widget _matchView(IMatchControls<LinesInput> controls) => LayoutBuilder(
    builder: (context, constraints) {
      final bounds = BoardPainter.boundsOfCells(_shown.cells);
      // A screen too short for the frame draws no board rather than a
      // mirrored one.
      final scale = max(
        0.0,
        min(
          (constraints.maxWidth * BoardPainter.widthShare - GameTheme.framing) /
              bounds.width,
          (constraints.maxHeight * 0.5 - GameTheme.framing) / bounds.height,
        ),
      );
      return Column(
        children: [
          _header(controls),
          const SizedBox(height: 12),
          GameEntrance.board(_board(controls, bounds, scale)),
          const SizedBox(height: 16),
          // The tray takes the height left under the board, so on a short
          // screen its slots shrink instead of overflowing.
          Flexible(child: GameEntrance.rise(_tray(scale))),
        ],
      );
    },
  );

  /// The board in its frame, where tray pieces are dropped.
  Widget _board(
    IMatchControls<LinesInput> controls,
    Rect bounds,
    double scale,
  ) => DragTarget<int>(
    key: const Key('board'),
    onAcceptWithDetails: (details) => _drop(controls, details, bounds, scale),
    // The losing fill repaints the board each time a row fills.
    builder: (context, _, _) => AnimatedBuilder(
      animation: _filledRows,
      builder: (context, child) => widget.look.framed(
        _motion.over(
          BoardPainter(
            cells: _shown.cells,
            // Two tear-offs of one method are equal, so the painter
            // would never repaint; while the fill runs, a new
            // function each time a row fills makes it repaint.
            fillOf: _fill.isAnimating ? (cell) => _fillOf(cell) : _fillOf,
            images: _images,
            scale: scale,
            topLeft: bounds.topLeft,
          ),
          _colorOf,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      child: SizedBox.fromSize(
        size: bounds.size * scale,
        // Marks the board's box, so a drop can be measured from it.
        child: KeyedSubtree(key: _boardKey, child: const SizedBox.expand()),
      ),
    ),
  );

  /// The pause button, the streak, the best score, the time and the
  /// score, in the look.
  Widget _header(IMatchControls<LinesInput> controls) => MatchHeader(
    buttons: [
      switch (_shown.phase) {
        PhaseView.playing => MatchHeader.squareButton(
          key: const Key('pause'),
          icon: Icons.pause_rounded,
          tooltip: Texts.of(context).pause,
          look: widget.look,
          onPressed: () =>
              _guard((texts) => texts.matchNotPaused, controls.pause()),
        ),
        // Over or not shown yet: the end pop-up offers a new game, and
        // the pause button is gone while a lost board fills.
        _ => const SizedBox(height: 52),
      },
      // A streak shows from the first clearing turn: the next one in a row
      // scores double (LIN-08).
      if (_shown.streak > 0) _StreakBadge(_shown.streak, widget.look.streak),
    ],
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

  /// The tallest a tray slot is drawn, in pixels.
  static const double _slotHeight = 96;

  /// The room between two tray slots, and inside the tray's panel.
  static const double _slotGap = 10;
  static const double _trayPadding = 12;

  /// The tray: a panel of slots, each an equal share of the width, that
  /// keep their size whether they hold a piece or not, so a piece leaving
  /// the tray never moves the others. A short screen makes the slots
  /// shorter. The whole slot is the piece's handle.
  Widget _tray(double boardScale) => LayoutBuilder(
    builder: (context, constraints) {
      final height = max(
        0.0,
        min(_slotHeight, constraints.maxHeight - 2 * _trayPadding - 3),
      );
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: NeonPanel(
            key: _trayKey,
            look: widget.look,
            rim: widget.look.boardRim,
            padding: const EdgeInsets.all(_trayPadding),
            child: Row(
              children: [
                for (var slot = 0; slot < _shown.tray.length; slot++) ...[
                  if (slot > 0) const SizedBox(width: _slotGap),
                  Expanded(
                    child: SizedBox(
                      height: height,
                      child: widget.look.inSlot(_slot(slot, boardScale)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );

  /// What tray [slot] holds: its piece, or nothing once it is played.
  Widget _slot(int slot, double boardScale) =>
      _shown.usedSlots.contains(slot) ||
          _placing.contains(slot) ||
          _shown.phase != PhaseView.playing
      ? SizedBox.expand(key: Key('tray-slot-$slot-unavailable'))
      : Padding(
          padding: const EdgeInsets.all(8),
          child: DraggablePiece(
            key: Key('tray-slot-$slot'),
            piece: _shown.tray[slot],
            slot: slot,
            style: widget.look.cellStyle,
            color: _colorOf(_shown.tray[slot].fill),
            traySize: boardScale * 0.5,
            boardScale: boardScale,
          ),
        );

  /// A cell's color: its piece's, or, on a lost board, its row's once the
  /// losing fill reaches it, or empty.
  Color _fillOf(CellKey cell) => switch (_shown.fills[cell]) {
    final color? => _colorOf(color),
    null when _shown.phase == PhaseView.lost => _rows.colorOf(
      cell,
      _filledRows.value,
      unfilled: widget.look.emptyCell,
      rowColor: _colorOf,
    ),
    null => widget.look.emptyCell,
  };

  /// Plays the dropped piece where its first footprint cell landed. A drop
  /// before the board has been laid out lands nowhere and plays nothing.
  void _drop(
    IMatchControls<LinesInput> controls,
    DragTargetDetails<int> details,
    Rect bounds,
    double scale,
  ) {
    final slot = details.data;
    final piece = _shown.tray[slot];
    final board = _boardKey.currentContext
        ?.findAncestorRenderObjectOfType<RenderBox>();
    if (board == null) return;
    final pixel = board.globalToLocal(
      details.offset + DraggablePiece.firstCellCenter(piece, scale),
    );
    final point = BoardPainter.toLayout(pixel, scale, bounds.topLeft);
    for (final CellView cell in _shown.cells) {
      if (cell.polygon.contains(point)) {
        setState(() => _placing.add(slot));
        _guard(
          (texts) => texts.pieceNotPlaced,
          controls
              .play(LinesInput(slot, cell.key))
              .whenComplete(() => _placed(slot)),
        );
        return;
      }
    }
  }

  /// Shows [slot] as the match has it again, once its move is over.
  void _placed(int slot) {
    if (mounted) setState(() => _placing.remove(slot));
  }

  /// Deals a new match in place of this one, which also replaces the kept
  /// match (new game, retry). If it fails, the player is told why and the
  /// screen keeps its "new game" button, so they can try again. Leaving the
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

  /// Waits for [action], a call on the match's controls, and tells the player
  /// if it fails, so a failing save never ends as an unhandled error.
  Future<void> _guard(
    String Function(AppLocalizations texts) what,
    Future<Object?> action,
  ) => action.then<void>(
    (_) {},
    onError: (Object error) => _showFailure(what, error),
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

/// Lines' streak (LIN-08): a flame and the number of clearing turns in a
/// row, in an orange glowing pill.
final class _StreakBadge extends StatelessWidget {
  const _StreakBadge(this.streak, this.color);

  final int streak;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final light = Color.alphaBlend(Colors.white.withValues(alpha: 0.3), color);
    return Container(
      key: const Key('streak'),
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 1.5),
        boxShadow: EffectsScope.glows(context, [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 12,
            // A glow around the pill, not inside it.
            blurStyle: BlurStyle.outer,
          ),
        ]),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded, color: light, size: 18),
          const SizedBox(width: 6),
          Text(
            Texts.of(context).streak(streak),
            style: MatchHeader.figures.copyWith(color: light, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
