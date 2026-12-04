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

import '../widgets/pause_overlay.dart';
import '../widgets/board_motion_player.dart';
import '../widgets/board_painter.dart';
import '../widgets/pause_on_leave.dart';
import 'defeat_screen.dart';
import 'match_end.dart';
import 'victory_screen.dart';

/// The Merge screen: the board with its numbered tiles, the score, pause
/// and a new game.
///
/// It only draws what its presenter shows (it is the presenter's
/// [IMatchView]) and passes the player's swipes back to it through its
/// [IUndoControls], as a [MergeInput]; the presenter turns it into the
/// slide and the rules decide it (AGENTS.md, rule 9). A swipe plays the
/// direction its view model finds nearest to it, so the screen holds no
/// grid math. Undo and redo take back or replay the last slide (MRG-10),
/// with the same spawned tile. When the match ends, it opens the victory or
/// defeat screen its phase calls for (APP-07).
final class MergeScreen extends StatefulWidget {
  /// Creates the screen; [startMatch] starts each new match and
  /// [showBest] shows the game's best score.
  const MergeScreen({
    super.key,
    required this.startMatch,
    required this.showBest,
  });

  /// Starts a match shown on the view it is given and gives back its
  /// controls, undo and redo included; `main` builds it.
  final Future<IUndoControls<MergeInput>> Function(
    IMatchView<MergeViewModel> view,
  )
  startMatch;

  /// Reads the game's best score and shows it on the view it is given;
  /// `main` builds it (APP-04).
  final Future<void> Function(IHighScoreView view) showBest;

  @override
  State<MergeScreen> createState() => _MergeScreenState();
}

final class _MergeScreenState extends State<MergeScreen>
    with SingleTickerProviderStateMixin
    implements IMatchView<MergeViewModel>, IHighScoreView {
  /// Plays the board's motions, drawn over the board.
  late final BoardMotionPlayer _motion = BoardMotionPlayer(this);

  late Future<IUndoControls<MergeInput>> _match;

  /// The last view model the presenter showed; set before [_match]
  /// completes, because starting a match shows it.
  late MergeViewModel _shown;

  /// The phase last shown, so the end of a match opens its screen once.
  PhaseView _phase = PhaseView.busy;

  /// How far the finger has moved since the swipe started, in pixels.
  Offset _swipe = Offset.zero;

  /// The shortest movement, in pixels, that counts as a swipe.
  static const double _minimumSwipe = 24;

  /// The tile colors, from 2 upward; past the last, they start again.
  static final List<Color> _tileColors = [
    Colors.lightBlue.shade100,
    Colors.lightBlue.shade300,
    Colors.teal.shade200,
    Colors.teal.shade400,
    Colors.green.shade400,
    Colors.lime.shade500,
    Colors.amber.shade400,
    Colors.orange.shade400,
    Colors.deepOrange.shade400,
    Colors.pink.shade300,
    Colors.purple.shade300,
  ];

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
    super.dispose();
  }

  @override
  Future<void> play(IBoardMotion motion) => motion.playOn(_motion);

  @override
  void show(MergeViewModel viewModel) {
    if (!mounted) return;
    _motion.clear();
    final changed = viewModel.phase != _phase;
    setState(() {
      _shown = viewModel;
      _phase = viewModel.phase;
    });
    if (changed) _openEndOf(viewModel.phase, viewModel.score);
    if (changed) _refreshBest();
  }

  /// Opens the victory or defeat screen when [phase] ends the match.
  void _openEndOf(PhaseView phase, int score) => openMatchEnd(
    context,
    phase,
    victory: (_) => VictoryScreen(
      result: 'Score: $score',
      actionLabel: 'New game',
      onAction: _newGame,
    ),
    defeat: (_) => DefeatScreen(score: score, onRetry: _newGame),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hexa Merge')),
    body: PauseOnLeave(
      onLeave: _pause,
      child: FutureBuilder(
        future: _match,
        builder: (context, snapshot) => switch (snapshot.data) {
          final controls? => _pausable(controls),
          null when snapshot.hasError => Center(
            child: Text('The match could not start: ${snapshot.error}'),
          ),
          null => const Center(child: CircularProgressIndicator()),
        },
      ),
    ),
  );

  /// The match, with the pause overlay over it while it is paused.
  Widget _pausable(IUndoControls<MergeInput> controls) => Stack(
    children: [
      _matchView(controls),
      if (_shown.phase == PhaseView.paused)
        Positioned.fill(
          child: PauseOverlay(
            onResume: () =>
                _guard('The match could not resume', controls.resume()),
            onRestart: _newGame,
            onMenu: () => Navigator.of(context).maybePop(),
          ),
        ),
    ],
  );

  Widget _matchView(IUndoControls<MergeInput> controls) => LayoutBuilder(
    builder: (context, constraints) {
      final bounds = BoardPainter.boundsOfCells(_shown.cells);
      final scale = min(
        constraints.maxWidth * BoardPainter.widthShare / bounds.width,
        constraints.maxHeight * 0.7 / bounds.height,
      );
      return Column(
        children: [
          _header(controls),
          GestureDetector(
            key: const Key('board'),
            onPanStart: (_) => _swipe = Offset.zero,
            onPanUpdate: (details) => _swipe += details.delta,
            onPanEnd: (_) => _slide(controls),
            child: CustomPaint(
              painter: BoardPainter(
                cells: _shown.cells,
                fillOf: _fillOf,
                scale: scale,
                topLeft: bounds.topLeft,
                overlay: (canvas, board) =>
                    _motion.paintOn(canvas, board, _colorOfTile),
                repaint: _motion,
              ),
              child: SizedBox.fromSize(
                size: bounds.size * scale,
                child: Stack(children: _tileNumbers(scale, bounds.topLeft)),
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _header(IUndoControls<MergeInput> controls) => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Score: ${_shown.score}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text('Best: $_best', key: const Key('best')),
          ],
        ),
        switch (_shown.phase) {
          PhaseView.playing => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: const Key('undo'),
                icon: const Icon(Icons.undo),
                tooltip: 'Undo',
                onPressed: () => _guard(
                  'The slide could not be taken back',
                  controls.undo(),
                ),
              ),
              IconButton(
                key: const Key('redo'),
                icon: const Icon(Icons.redo),
                tooltip: 'Redo',
                onPressed: () => _guard(
                  'The slide could not be played again',
                  controls.redo(),
                ),
              ),
              IconButton(
                key: const Key('pause'),
                icon: const Icon(Icons.pause),
                onPressed: () =>
                    _guard('The match could not pause', controls.pause()),
              ),
            ],
          ),
          PhaseView.paused => const SizedBox.shrink(),
          _ => FilledButton(
            key: const Key('new-game'),
            onPressed: _newGame,
            child: const Text('New game'),
          ),
        },
      ],
    ),
  );

  /// The number of each tile, centred on its cell.
  List<Widget> _tileNumbers(double scale, Offset topLeft) {
    final side = scale * 1.2;
    return [
      for (final cell in _shown.cells)
        if (_shown.tiles[cell.key] case final value?)
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: BoardPainter.toPixels(
                cell.polygon.center,
                scale,
                topLeft,
              ),
              width: side,
              height: side,
            ),
            child: FittedBox(
              child: Text(
                '$value',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
    ];
  }

  Color _fillOf(CellKey cell) => switch (_shown.tiles[cell]) {
    final value? => _colorOfTile(value),
    null => Colors.grey.shade300,
  };

  /// The color of a tile showing [value].
  static Color _colorOfTile(int value) =>
      _tileColors[(_log2(value) - 1) % _tileColors.length];

  /// The power of two [value] is: 1 for 2, 2 for 4, and so on.
  static int _log2(int value) => value.bitLength - 1;

  /// Plays the slide the finished swipe points to; a swipe shorter than
  /// [_minimumSwipe], or one made while the match is not running, plays
  /// nothing.
  void _slide(IUndoControls<MergeInput> controls) {
    if (_swipe.distance < _minimumSwipe) return;
    if (_shown.phase != PhaseView.playing) return;
    _guard(
      'The slide could not be played',
      controls.play(MergeInput(_shown.nearestTo(Point(_swipe.dx, _swipe.dy)))),
    );
  }

  /// Deals a new match in place of this one, which also replaces the kept
  /// match (new game, retry). If it fails, the player is told why and the
  /// screen keeps its "new game" button, so they can try again.
  void _newGame() => _match
      .then((controls) => controls.restart())
      .catchError(
        (Object error) => _showFailure('A new game could not start', error),
      );

  /// Pauses the match when the player leaves or the app is hidden, so the
  /// kept match reopens paused (LIN-13, MRG-13). A match that never started
  /// has nothing to pause; a pause that fails is told to the player.
  void _pause() => _match.then(
    (controls) => controls.pause().catchError(
      (Object error) => _showFailure('The match could not pause', error),
    ),
    onError: (Object _) {},
  );

  /// Waits for [action], a call on the match's controls, and tells the player
  /// if it fails, so a failing save never ends as an unhandled error.
  Future<void> _guard(String what, Future<Object?> action) => action.then<void>(
    (_) {},
    onError: (Object error) => _showFailure(what, error),
  );

  /// Tells the player that [what] failed, and why, while the screen shows.
  void _showFailure(String what, Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$what: $error')));
  }
}
