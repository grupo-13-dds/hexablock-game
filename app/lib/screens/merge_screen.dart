import 'dart:math';

import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:adapters/presenters/merge/merge_view_model.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:flutter/material.dart';

import '../widgets/board_painter.dart';
import 'defeat_screen.dart';
import 'victory_screen.dart';

/// The Merge screen: the board with its numbered tiles, the score, pause
/// and a new game.
///
/// It only draws what its presenter shows (it is the presenter's
/// [IMatchView]) and passes the player's swipes back to it; the rules
/// decide every slide (AGENTS.md, rule 9). A swipe plays the direction its
/// view model finds nearest to it, so the screen holds no grid math. Undo
/// and redo take back or replay the last slide (MRG-10). When the match
/// ends, it opens the victory or defeat screen its phase calls for
/// (APP-07).
final class MergeScreen extends StatefulWidget {
  /// Creates the screen; [startMatch] starts each new match, and [undo] and
  /// [redo] are what its buttons do to the match.
  const MergeScreen({
    super.key,
    required this.startMatch,
    required this.undo,
    required this.redo,
  });

  /// Starts a match shown on the view it is given; `main` builds it.
  final Future<
    MatchPresenter<
      MergeTile,
      SlideMove,
      MergeState,
      UndoableGameSession<MergeTile, SlideMove, MergeState>,
      MergeViewModel
    >
  >
  Function(IMatchView<MergeViewModel> view)
  startMatch;

  /// Takes the last slide back; `main` runs the undo use case on the
  /// match's session, which only an undoable session allows.
  final Future<ActionResult> Function(
    UndoableGameSession<MergeTile, SlideMove, MergeState> session,
  )
  undo;

  /// Plays the slide taken back again, with the same spawned tile.
  final Future<ActionResult> Function(
    UndoableGameSession<MergeTile, SlideMove, MergeState> session,
  )
  redo;

  @override
  State<MergeScreen> createState() => _MergeScreenState();
}

final class _MergeScreenState extends State<MergeScreen>
    implements IMatchView<MergeViewModel> {
  late Future<
    MatchPresenter<
      MergeTile,
      SlideMove,
      MergeState,
      UndoableGameSession<MergeTile, SlideMove, MergeState>,
      MergeViewModel
    >
  >
  _match;

  /// The last view model the presenter showed; set before [_match]
  /// completes, because starting a match shows it.
  late MergeViewModel _shown;

  /// The phase last shown, so the end of a match opens its screen once.
  MatchPhase _phase = MatchPhase.menu;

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
  }

  @override
  void show(MergeViewModel viewModel) {
    if (!mounted) return;
    final changed = viewModel.phase != _phase;
    setState(() {
      _shown = viewModel;
      _phase = viewModel.phase;
    });
    if (changed) _openEndOf(viewModel.phase, viewModel.score);
  }

  /// Opens the victory or defeat screen when [phase] ends the match; the
  /// other phases open nothing.
  void _openEndOf(MatchPhase phase, int score) {
    final Widget end;
    switch (phase) {
      case MatchPhase.victory:
        end = VictoryScreen(score: score, onNewGame: _newGame);
      case MatchPhase.gameOver:
        end = DefeatScreen(score: score, onRetry: _newGame);
      case MatchPhase.menu ||
          MatchPhase.playing ||
          MatchPhase.paused ||
          MatchPhase.resolving:
        return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => end));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hexa Merge')),
    body: FutureBuilder(
      future: _match,
      builder: (context, snapshot) => switch (snapshot.data) {
        final presenter? => _matchView(presenter),
        null when snapshot.hasError => Center(
          child: Text('The match could not start: ${snapshot.error}'),
        ),
        null => const Center(child: CircularProgressIndicator()),
      },
    ),
  );

  Widget _matchView(
    MatchPresenter<
      MergeTile,
      SlideMove,
      MergeState,
      UndoableGameSession<MergeTile, SlideMove, MergeState>,
      MergeViewModel
    >
    presenter,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final bounds = BoardPainter.boundsOf(_shown.cells);
      final scale = min(
        constraints.maxWidth / bounds.width,
        constraints.maxHeight * 0.7 / bounds.height,
      );
      return Column(
        children: [
          _header(presenter),
          GestureDetector(
            key: const Key('board'),
            onPanStart: (_) => _swipe = Offset.zero,
            onPanUpdate: (details) => _swipe += details.delta,
            onPanEnd: (_) => _slide(presenter),
            child: CustomPaint(
              painter: BoardPainter(
                cells: _shown.cells,
                fillOf: _fillOf,
                scale: scale,
                topLeft: bounds.topLeft,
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

  Widget _header(
    MatchPresenter<
      MergeTile,
      SlideMove,
      MergeState,
      UndoableGameSession<MergeTile, SlideMove, MergeState>,
      MergeViewModel
    >
    presenter,
  ) => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Score: ${_shown.score}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        switch (_shown.phase) {
          MatchPhase.playing => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: const Key('undo'),
                icon: const Icon(Icons.undo),
                tooltip: 'Undo',
                onPressed: () => presenter.apply(widget.undo),
              ),
              IconButton(
                key: const Key('redo'),
                icon: const Icon(Icons.redo),
                tooltip: 'Redo',
                onPressed: () => presenter.apply(widget.redo),
              ),
              IconButton(
                key: const Key('pause'),
                icon: const Icon(Icons.pause),
                onPressed: presenter.pause,
              ),
            ],
          ),
          MatchPhase.paused => TextButton.icon(
            key: const Key('resume'),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Paused: resume'),
            onPressed: presenter.resume,
          ),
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
        if (_shown.tiles[cell.coord] case final value?)
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: BoardPainter.toPixels(cell.center, scale, topLeft),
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

  Color _fillOf(ICoord cell) => switch (_shown.tiles[cell]) {
    final value? => _tileColors[(_log2(value) - 1) % _tileColors.length],
    null => Colors.grey.shade300,
  };

  /// The power of two [value] is: 1 for 2, 2 for 4, and so on.
  static int _log2(int value) => value.bitLength - 1;

  /// Plays the slide the finished swipe points to; a swipe shorter than
  /// [_minimumSwipe], or one made while the match is not running, plays
  /// nothing.
  void _slide(
    MatchPresenter<
      MergeTile,
      SlideMove,
      MergeState,
      UndoableGameSession<MergeTile, SlideMove, MergeState>,
      MergeViewModel
    >
    presenter,
  ) {
    if (_swipe.distance < _minimumSwipe) return;
    if (_shown.phase != MatchPhase.playing) return;
    presenter.play(SlideMove(_shown.nearestTo(Point(_swipe.dx, _swipe.dy))));
  }

  void _newGame() => setState(() => _match = widget.startMatch(this));
}
