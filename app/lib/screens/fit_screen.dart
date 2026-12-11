import 'dart:math';

import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_view.dart';
import 'package:adapters/presenters/fit/fit_input.dart';
import 'package:adapters/presenters/fit/fit_view_model.dart';
import 'package:adapters/presenters/i_board_motion.dart';
import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/i_undo_controls.dart';
import 'package:adapters/presenters/phase_view.dart';
import 'package:adapters/presenters/piece_view.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/texts.dart';
import '../widgets/pause_overlay.dart';
import '../widgets/game_entrance.dart';
import '../widgets/i_gesture_help.dart';
import '../widgets/match_scaffold.dart';
import '../widgets/match_title_bar.dart';
import '../widgets/neon_panel.dart';
import '../widgets/no_gesture_help.dart';
import '../widgets/star_rating.dart';
import '../widgets/board_motion_player.dart';
import '../widgets/board_painter.dart';
import '../widgets/cell_image_cache.dart';
import '../widgets/match_header.dart';
import '../widgets/draggable_piece.dart';
import '../widgets/elapsed_time.dart';
import '../widgets/defeat_overlay.dart';
import '../widgets/match_end_overlay.dart';
import '../widgets/pause_on_leave.dart';
import '../widgets/victory_overlay.dart';
import '../theme/game_theme.dart';
import '../theme/fit_palette.dart';
import '../widgets/match_stat.dart';
import '../theme/effects_scope.dart';

/// The Fit screen: the figure, the tray, undo, redo and pause, drawn as
/// the approved design's `Fit` board in a [MatchScaffold], the level's
/// name beside the game's.
///
/// It only draws what its presenter shows (it is the presenter's
/// [IMatchView]) and passes the player's actions back to it through its
/// [IUndoControls], as a [FitInput] made of indexes; the presenter turns it
/// into the placement and the rules decide it (AGENTS.md, rule 9). The
/// player turns a tray piece 60° either way before placing it (FIT-06;
/// turning is not a move, FIT-10), then drags it onto the figure. Undo and
/// redo take back or place again the last piece (FIT-09). When the level
/// is won, the victory pop-up shows its stars and offers [nextLabel]
/// (APP-07). While the level is played, [help] may show the drag after a
/// while without input.
final class FitScreen extends StatefulWidget {
  /// Creates the screen of level [level]; [startMatch] starts the level, and
  /// the victory button, labelled [nextLabel], runs [onNext].
  const FitScreen({
    super.key,
    this.look = GameTheme.neonArcade,
    this.pieces = fitPalette,
    required this.level,
    required this.startMatch,
    required this.nextLabel,
    required this.onNext,
    this.help = const NoGestureHelp(),
  });

  /// The colors the screen draws with, given by `main`.
  final GameTheme look;

  /// The game's piece colors, by piece number, given by `main`.
  final List<Color> pieces;

  /// The level's number, shown on top.
  final int level;

  /// Starts the level, shown on the view it is given, and gives back its
  /// controls, undo and redo included; `main` builds it.
  final Future<IUndoControls<FitInput>> Function(IMatchView<FitViewModel> view)
  startMatch;

  /// What the victory pop-up's main button says.
  final String nextLabel;

  /// What the victory pop-up's main button does.
  final VoidCallback onNext;

  /// The gesture help laid over the match, given by `main` with this
  /// game's gesture; none by default.
  final IGestureHelp help;

  @override
  State<FitScreen> createState() => _FitScreenState();
}

final class _FitScreenState extends State<FitScreen>
    with SingleTickerProviderStateMixin
    implements IMatchView<FitViewModel> {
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

  late final Future<IUndoControls<FitInput>> _match = widget.startMatch(this);

  /// The last view model the presenter showed; set before [_match]
  /// completes, because starting a match shows it.
  late FitViewModel _shown;

  /// The phase last shown, so the end of a level opens its screen once.
  PhaseView _phase = PhaseView.busy;

  /// How many restarts are under way. While one is, a pause is sent even
  /// though the screen shows the old match paused or over: it waits for the
  /// deal, so it reaches the new match (see [_pause]).
  int _restartsUnderway = 0;

  /// How many steps each slot's piece is turned, by slot; 0 when absent.
  final Map<int, int> _turns = {};

  final GlobalKey _boardKey = GlobalKey();

  /// Marks the tray, where the gesture help's drag starts.
  final GlobalKey _trayKey = GlobalKey();

  /// The tray slots whose piece was dropped on the board and is being
  /// played: they show empty at once, not only once the move's motions are
  /// over, and come back if the move is refused.
  final Set<int> _placing = {};

  /// Turns the tray's pages.
  final PageController _pages = PageController();

  /// The tray's page in sight.
  int _page = 0;

  @override
  void dispose() {
    _motion.dispose();
    _images.dispose();
    _pages.dispose();
    super.dispose();
  }

  @override
  Future<void> play(IBoardMotion motion) => motion.playOn(_motion);

  @override
  bool get isOpen => mounted;

  @override
  void show(FitViewModel viewModel) {
    if (!mounted) return;
    _motion.clear();
    setState(() {
      _shown = viewModel;
      _phase = viewModel.phase;
    });
  }

  /// The victory pop-up, over the figure, once the level is won: its
  /// stars, then its time and moves.
  Widget _end() => MatchEndOverlay(
    phase: _shown.phase,
    victory: (_) => VictoryOverlay(
      look: widget.look,
      title: Texts.of(
        context,
      ).levelComplete(Texts.of(context).levelNumber(widget.level)),
      badge: StarRating(earned: _shown.stars, look: widget.look),
      result: _finalCounts(),
      actionLabel: widget.nextLabel,
      onAction: widget.onNext,
    ),
    // A level cannot be lost (FIT-08); a defeat would replay the level.
    defeat: (_) => DefeatOverlay(
      look: widget.look,
      result: _finalCounts(),
      onRetry: _restart,
    ),
  );

  /// The level's time and moves as it ended, each in its panel (FIT-10,
  /// FIT-11).
  Widget _finalCounts() => Row(
    children: [
      Expanded(
        child: _finalCount(
          MatchStat(
            key: const Key('final-time'),
            label: Texts.of(context).timeLabel,
            value: ElapsedTime.text(_shown.elapsed),
            labelColor: widget.look.mutedText,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _finalCount(
          MatchStat(
            key: const Key('final-moves'),
            label: Texts.of(context).movesLabel,
            value: '${_shown.moves}',
            labelColor: widget.look.mutedText,
          ),
        ),
      ),
    ],
  );

  Widget _finalCount(Widget stat) => NeonPanel(
    look: widget.look,
    rim: widget.look.boardRim,
    padding: const EdgeInsets.all(12),
    child: stat,
  );

  @override
  Widget build(BuildContext context) => MatchScaffold(
    look: widget.look,
    title: 'Hexa Fit',
    titleEnd: MatchTitleBar.tag(
      Texts.of(context).levelNumber(widget.level),
      widget.look.magenta,
    ),
    // Time spent away from the level never counts (FIT-11).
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
              ).failure(Texts.of(context).levelNotStarted, '${snapshot.error}'),
            ),
          ),
          null => const Center(child: CircularProgressIndicator()),
        },
      ),
    ),
  );

  /// The level, with the pause pop-up over it while it is paused, and the
  /// victory pop-up once it is won.
  Widget _pausable(IUndoControls<FitInput> controls) => Stack(
    children: [
      widget.help.over(
        _matchView(controls),
        active: _shown.phase == PhaseView.playing,
        board: _boardKey,
        start: _trayKey,
      ),
      Positioned.fill(child: _end()),
      if (_shown.phase == PhaseView.paused)
        Positioned.fill(
          child: PauseOverlay(
            look: widget.look,
            onResume: () =>
                _guard((texts) => texts.levelNotResumed, controls.resume()),
            onRestart: _restart,
            onMenu: () => Navigator.of(context).maybePop(),
          ),
        ),
    ],
  );

  Widget _matchView(IUndoControls<FitInput> controls) => LayoutBuilder(
    builder: (context, constraints) {
      // A short screen (a split screen, a small phone) lays the counters
      // beside the stars instead of in their panel, so the board and the
      // tray keep more room.
      final roomy = constraints.maxHeight >= _roomyHeight;
      return Column(
        children: [
          _header(controls, roomy: roomy),
          const SizedBox(height: _gap),
          Expanded(
            child: LayoutBuilder(
              builder: (context, area) => _playArea(controls, area),
            ),
          ),
        ],
      );
    },
  );

  /// The board over the tray, in [area]. The tray's height is set first,
  /// from the width, so its squares are the same on every level, and the
  /// board fits the room left above it.
  Widget _playArea(IUndoControls<FitInput> controls, BoxConstraints area) {
    final bounds = BoardPainter.boundsOfCells(_shown.cells);
    final side = _squareSide(area);
    // A screen too short for the frame draws no board rather than a
    // mirrored one.
    final scale = max(
      0.0,
      min(
        (area.maxWidth * BoardPainter.widthShare - GameTheme.framing) /
            bounds.width,
        (area.maxHeight - _trayHeight(side) - 2 * _gap - GameTheme.framing) /
            bounds.height,
      ),
    );
    final pieces = _pieceScale(side, scale);
    return Column(
      children: [
        Expanded(
          child: Center(
            child: GameEntrance.board(_board(controls, bounds, scale)),
          ),
        ),
        const SizedBox(height: _gap),
        GameEntrance.rise(_tray(side, scale, pieces)),
        const SizedBox(height: _gap),
      ],
    );
  }

  /// The figure in its frame, where tray pieces are dropped.
  Widget _board(IUndoControls<FitInput> controls, Rect bounds, double scale) =>
      DragTarget<int>(
        key: const Key('board'),
        onAcceptWithDetails: (details) =>
            _drop(controls, details, bounds, scale),
        builder: (context, _, _) => widget.look.framed(
          _motion.over(
            BoardPainter(
              cells: _shown.cells,
              fillOf: _fillOf,
              images: _images,
              scale: scale,
              topLeft: bounds.topLeft,
            ),
            _colorOf,
            child: SizedBox.fromSize(
              size: bounds.size * scale,
              // Marks the board's box, so a drop can be measured from it.
              child: KeyedSubtree(
                key: _boardKey,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );

  /// The pause, undo and redo buttons, the stars once the level is won,
  /// and a panel with the time and the moves, in the look.
  Widget _header(IUndoControls<FitInput> controls, {required bool roomy}) =>
      MatchHeader(
        buttons: switch (_shown.phase) {
          PhaseView.playing => [
            MatchHeader.squareButton(
              key: const Key('pause'),
              icon: Icons.pause_rounded,
              tooltip: Texts.of(context).pause,
              look: widget.look,
              onPressed: () =>
                  _guard((texts) => texts.levelNotPaused, controls.pause()),
            ),
            MatchHeader.squareButton(
              key: const Key('undo'),
              icon: Icons.undo_rounded,
              tooltip: Texts.of(context).undo,
              look: widget.look,
              onPressed: () =>
                  _guard((texts) => texts.pieceNotTakenBack, controls.undo()),
            ),
            MatchHeader.squareButton(
              key: const Key('redo'),
              icon: Icons.redo_rounded,
              tooltip: Texts.of(context).redo,
              look: widget.look,
              onPressed: () =>
                  _guard((texts) => texts.pieceNotPlacedAgain, controls.redo()),
            ),
          ],
          _ => [const SizedBox(height: 52)],
        },
        corner: roomy
            ? _stars()
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _time(controls),
                    const SizedBox(width: 14),
                    _moves(),
                    const SizedBox(width: 14),
                    _stars(),
                  ],
                ),
              ),
        headline: roomy
            ? Padding(
                padding: const EdgeInsets.only(top: 14),
                child: NeonPanel(
                  look: widget.look,
                  rim: widget.look.boardRim,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(child: _time(controls)),
                        VerticalDivider(width: 1, color: widget.look.cellEdge),
                        Expanded(child: _moves()),
                      ],
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      );

  /// The level's stars, once it is won: a level gives them only then
  /// (FIT-12), so a level being played shows none.
  Widget _stars() => _shown.phase == PhaseView.won
      ? _HudStars(earned: _shown.stars, look: widget.look)
      : const SizedBox.shrink();

  /// The body height from which the counters get their own panel.
  static const double _roomyHeight = 500;

  /// The level's playing time, under its label; a paused or won level's
  /// time does not move (FIT-11).
  Widget _time(IUndoControls<FitInput> controls) => _counter(
    Texts.of(context).timeLabel,
    ElapsedTime(
      shown: _shown.elapsed,
      running: _shown.phase == PhaseView.playing,
      read: controls.elapsed,
      wording: ElapsedTime.bare,
      style: _counterStyle,
    ),
  );

  /// The level's moves, under their label (FIT-10).
  Widget _moves() => _counter(
    Texts.of(context).movesLabel,
    Text('${_shown.moves}', key: const Key('moves'), style: _counterStyle),
  );

  /// How a counter's number is drawn: large tabular figures.
  TextStyle get _counterStyle =>
      MatchHeader.figures.copyWith(fontSize: 24, color: widget.look.text);

  /// A counter of the panel: [label] small over [value].
  Widget _counter(String label, Widget value) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // A long label ("MOVIMIENTOS") shrinks rather than overflow.
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, style: MatchHeader.label(widget.look.mutedText)),
      ),
      const SizedBox(height: 2),
      value,
    ],
  );

  /// The largest side, in pixels, of a tray square.
  static const double _slotSide = 140;

  /// The height of a slot's row of turn buttons: Material's smallest touch
  /// target. A slot narrower than the two buttons still shrinks them.
  static const double _turnButtonsHeight = 48;

  /// The smallest tray square, so a piece stays in view and can be dragged
  /// on any screen.
  static const double _smallestSlotSide = 40;

  /// The most of the play area's height the tray takes before its squares
  /// shrink.
  static const double _trayShare = 0.4;

  /// The slots on one page of the tray; a level with more pieces shows them
  /// on further pages (FIT-04).
  static const int _slotsPerPage = 3;

  /// The room around the board and the tray, and between them.
  static const double _gap = 14;

  /// The room between the tray and the screen's sides.
  static const double _trayMargin = 16;

  /// The room inside the tray's panel, and the room its rim takes.
  static const double _trayPadding = 10;
  static const double _rimRoom = 4;

  /// The room between two slots of a page.
  static const double _slotGap = 6;

  /// The height of the row of page dots, and the width each dot can be
  /// tapped across.
  static const double _dotsHeight = 28;
  static const double _dotWidth = 32;

  /// How long turning a page takes.
  static const Duration _pageTurn = Duration(milliseconds: 300);

  /// The room left around a piece inside its square.
  static const double _slotInset = 8;

  /// The largest a tray hex may be, as a share of a board hex.
  static const double _trayShareOfBoard = 0.6;

  /// Whether the level has more pieces than one page holds.
  bool get _paged => _shown.tray.length > _slotsPerPage;

  /// How many pages the level's pieces take.
  int get _pageCount => max(1, (_shown.tray.length / _slotsPerPage).ceil());

  /// The tray's height around squares of [side].
  double _trayHeight(double side) =>
      2 * _trayPadding + side + _turnButtonsHeight + (_paged ? _dotsHeight : 0);

  /// The side of every tray square: a third of the tray's inside, the same
  /// on every level, shrunk only when the tray would take more than
  /// [_trayShare] of [area]'s height, never below [_smallestSlotSide].
  double _squareSide(BoxConstraints area) {
    final inside = area.maxWidth - 2 * (_trayMargin + _trayPadding) - _rimRoom;
    final byWidth = ((inside - (_slotsPerPage - 1) * _slotGap) / _slotsPerPage)
        .floorToDouble();
    final byHeight = (area.maxHeight * _trayShare - _trayHeight(0))
        .floorToDouble();
    return max(_smallestSlotSide, min(_slotSide, min(byWidth, byHeight)));
  }

  /// Pixels per layout unit for every piece in the tray: the largest at
  /// which each piece, in each of its turns, fits a square of [side] with
  /// [_slotInset] around it, and never above [_trayShareOfBoard] of
  /// [boardScale]. Every tray hex is the same size, and turning a piece
  /// never resizes it.
  double _pieceScale(double side, double boardScale) {
    var scale = boardScale * _trayShareOfBoard;
    for (final turns in _shown.tray) {
      for (final piece in turns) {
        final longest = BoardPainter.boundsOf(piece.cells).longestSide;
        if (longest > 0) scale = min(scale, (side - 2 * _slotInset) / longest);
      }
    }
    return max(0.0, scale);
  }

  /// Whether [slot]'s piece cannot be dragged: it is placed, being placed,
  /// or the level is not being played.
  bool _unavailable(int slot) =>
      _shown.usedSlots.contains(slot) ||
      _placing.contains(slot) ||
      _shown.phase != PhaseView.playing;

  /// The tray, as wide as the screen allows on every level: the level's
  /// pieces in their slots, [_slotsPerPage] to a page, in the level's order
  /// (FIT-04). A sideways swipe or a tap on a dot turns the page; a placed
  /// piece leaves its slot empty, so no other piece moves. The whole square
  /// is the piece's handle, picked up by a drag that starts up or down.
  Widget _tray(double side, double boardScale, double pieces) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _trayMargin),
    child: NeonPanel(
      key: _trayKey,
      look: widget.look,
      rim: widget.look.boardRim,
      padding: const EdgeInsets.all(_trayPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: side + _turnButtonsHeight,
            child: PageView(
              controller: _pages,
              physics: const _QuickSettlePhysics(),
              onPageChanged: (page) => setState(() => _page = page),
              children: [
                for (var page = 0; page < _pageCount; page++)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (
                        var slot = page * _slotsPerPage;
                        slot <
                            min(_shown.tray.length, (page + 1) * _slotsPerPage);
                        slot++
                      ) ...[
                        if (slot > page * _slotsPerPage)
                          const SizedBox(width: _slotGap),
                        _slot(slot, side, boardScale, pieces),
                      ],
                    ],
                  ),
              ],
            ),
          ),
          if (_paged) _dots(),
        ],
      ),
    ),
  );

  /// One dot per page, the shown page's lit; a tap on a dot turns to its
  /// page, or jumps there on a phone set to reduce motion.
  Widget _dots() => SizedBox(
    height: _dotsHeight,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var page = 0; page < _pageCount; page++)
          Semantics(
            button: true,
            selected: page == _page,
            label: Texts.of(context).piecesPage(page + 1, _pageCount),
            child: GestureDetector(
              key: Key('tray-page-$page'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _reduceMotion
                  ? _pages.jumpToPage(page)
                  : _pages.animateToPage(
                      page,
                      duration: _pageTurn,
                      curve: Curves.easeOutCubic,
                    ),
              child: SizedBox(
                width: _dotWidth,
                height: _dotsHeight,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: page == _page
                          ? widget.look.mutedText
                          : widget.look.cellEdge,
                    ),
                    child: const SizedBox(width: 8, height: 8),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  /// One tray slot, [side] wide: its piece, drawn [pieces] pixels per
  /// layout unit and [boardScale] while dragged, and its turn buttons, or
  /// the same room left empty once the piece is placed.
  Widget _slot(int slot, double side, double boardScale, double pieces) =>
      SizedBox(
        width: side,
        child: _unavailable(slot)
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _slotSquare(
                    SizedBox(key: Key('tray-slot-$slot-unavailable')),
                  ),
                  const SizedBox(height: _turnButtonsHeight),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _slotSquare(
                    DraggablePiece(
                      key: Key('tray-slot-$slot'),
                      piece: _turned(slot),
                      slot: slot,
                      style: widget.look.cellStyle,
                      color: _colorOf(_turned(slot).fill),
                      traySize: pieces,
                      boardScale: boardScale,
                      verticalOnly: true,
                    ),
                  ),
                  // A narrow slot shrinks its buttons rather than overflow.
                  SizedBox(
                    height: _turnButtonsHeight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            key: Key('turn-left-$slot'),
                            color: widget.look.text,
                            icon: const Icon(Icons.rotate_left_rounded),
                            tooltip: Texts.of(context).turnLeft,
                            onPressed: () => _turn(slot, 1),
                          ),
                          IconButton(
                            key: Key('turn-right-$slot'),
                            color: widget.look.text,
                            icon: const Icon(Icons.rotate_right_rounded),
                            tooltip: Texts.of(context).turnRight,
                            onPressed: () => _turn(slot, -1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      );

  /// [child] in a slot's square.
  Widget _slotSquare(Widget child) =>
      AspectRatio(aspectRatio: 1, child: widget.look.inSlot(child));

  /// The piece in [slot], turned as the player left it.
  PieceView _turned(int slot) => _shown.tray[slot][_turnOf(slot)];

  int _turnOf(int slot) => _turns[slot] ?? 0;

  /// Turns [slot]'s piece one step: +1 is counter-clockwise on screen, -1
  /// clockwise. Turning is not a move (FIT-10), so only the screen keeps it
  /// until the piece is placed.
  void _turn(int slot, int step) {
    final turns = _shown.tray[slot].length;
    setState(() => _turns[slot] = (_turnOf(slot) + step + turns) % turns);
  }

  /// Plays the level again from the start, through the same controls, as
  /// Lines and Merge deal a new game.
  ///
  /// The pieces' turns are cleared at once, so the restarted level never
  /// shows the left one's, and cleared again once it is shown, since the
  /// player may turn a piece of the old level meanwhile. If the restart is
  /// ignored or fails, the old level's turns come back, unless the player
  /// turned that piece again meanwhile. Leaving the screen or the app while
  /// it restarts pauses the restarted level (see [_pause]), so time away
  /// never counts (FIT-11).
  void _restart() {
    final turns = Map.of(_turns);
    setState(() {
      _turns.clear();
      _page = 0;
    });
    if (_pages.hasClients) _pages.jumpToPage(0);
    void keepTurns() {
      if (!mounted) return;
      setState(
        () =>
            turns.forEach((slot, turn) => _turns.putIfAbsent(slot, () => turn)),
      );
    }

    _restartsUnderway++;
    _match
        .then<void>(
          (controls) => _guard(
            (texts) => texts.levelNotRestarted,
            controls.restart().then<void>(
              (restarted) {
                if (!restarted) return keepTurns();
                if (mounted) setState(_turns.clear);
              },
              onError: (Object error) {
                keepTurns();
                throw error;
              },
            ),
          ),
          onError: (Object _) {},
        )
        .whenComplete(() => _restartsUnderway--);
  }

  Color _colorOf(int piece) {
    final colors = widget.pieces;
    return colors[piece % colors.length];
  }

  Color _fillOf(CellKey cell) => switch (_shown.fills[cell]) {
    final piece? => _colorOf(piece),
    null => widget.look.emptyCell,
  };

  /// Places the dropped piece, turned as shown, where its first footprint
  /// cell landed. A drop before the board has been laid out places nothing.
  Future<void> _drop(
    IUndoControls<FitInput> controls,
    DragTargetDetails<int> details,
    Rect bounds,
    double scale,
  ) async {
    final slot = details.data;
    final piece = _turned(slot);
    final board = _boardKey.currentContext
        ?.findAncestorRenderObjectOfType<RenderBox>();
    if (board == null) return;
    final pixel = board.globalToLocal(
      details.offset + DraggablePiece.firstCellCenter(piece, scale),
    );
    final point = BoardPainter.toLayout(pixel, scale, bounds.topLeft);
    for (final CellView cell in _shown.cells) {
      if (cell.polygon.contains(point)) {
        Future<void> place() async {
          setState(() => _placing.add(slot));
          try {
            final accepted = await controls.play(
              FitInput(slot, cell.key, _turnOf(slot)),
            );
            if (accepted && mounted) setState(() => _turns.remove(slot));
          } finally {
            if (mounted) setState(() => _placing.remove(slot));
          }
        }

        await _guard((texts) => texts.pieceNotPlaced, place());
        return;
      }
    }
  }

  /// The phases with nothing to pause.
  static const Set<PhaseView> _settled = {
    PhaseView.won,
    PhaseView.lost,
    PhaseView.paused,
  };

  /// Pauses the level when the player leaves the screen or hides the app,
  /// telling the player if the pause fails; a level that never started has
  /// nothing to pause.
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
    _match.then<void>(
      (controls) => _guard((texts) => texts.levelNotPaused, controls.pause()),
      onError: (Object _) {},
    );
  }

  /// Waits for [action] and tells the player that [what] failed, and why,
  /// if it fails, so a failing save never ends as an unhandled error.
  Future<void> _guard(
    String Function(AppLocalizations texts) what,
    Future<Object?> action,
  ) => action.then<void>(
    (_) {},
    onError: (Object error) => _showFailure(what, error),
  );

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

/// The stars a won level gave (FIT-12), small in the heads-up display:
/// lit in the look's record color, the rest dim.
final class _HudStars extends StatelessWidget {
  const _HudStars({required this.earned, required this.look});

  final int earned;
  final GameTheme look;

  /// How many stars a level can give.
  static const int _of = 3;

  @override
  Widget build(BuildContext context) => Semantics(
    key: const Key('stars'),
    label: Texts.of(context).starsOf(earned, _of),
    // Its own layer: the glowing stars are blurred again whenever their
    // layer is redrawn, and the clock beside them ticks every second.
    child: RepaintBoundary(
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _of; i++)
              Icon(
                Icons.star_rounded,
                size: 26,
                color: i < earned ? look.record : look.cellEdge,
                shadows: EffectsScope.glows(context, [
                  if (i < earned)
                    Shadow(
                      color: look.record.withValues(alpha: 0.35),
                      blurRadius: 6,
                    ),
                ]),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Settles a tray page in under 0.3 s, against about 1 s with Flutter's
/// default spring.
/// While a page still moves, Flutter ignores touches on its pieces, so a
/// slow settle made the player wait before picking up a piece (FIT-04).
final class _QuickSettlePhysics extends ScrollPhysics {
  const _QuickSettlePhysics({super.parent});

  @override
  _QuickSettlePhysics applyTo(ScrollPhysics? ancestor) =>
      _QuickSettlePhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
    mass: 0.5,
    stiffness: 1500,
    ratio: 1.1,
  );
}
