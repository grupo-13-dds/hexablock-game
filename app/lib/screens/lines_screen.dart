import 'dart:math';

import 'package:adapters/presenters/cell_view.dart';
import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/lines/lines_view_model.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/lines/color.dart' as lines;
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:flutter/material.dart';

import '../widgets/board_painter.dart';
import '../widgets/draggable_piece.dart';
import 'defeat_screen.dart';
import 'match_end.dart';
import 'victory_screen.dart';

/// The Lines screen: the board, the tray, the score, pause and a new game.
///
/// It only draws what its presenter shows (it is the presenter's
/// [IMatchView]) and passes the player's actions back to it; the rules
/// decide every move (AGENTS.md, rule 9). The player drags a tray piece
/// onto the board. When the match ends, it opens the victory or defeat
/// screen its phase calls for (APP-07).
final class LinesScreen extends StatefulWidget {
  /// Creates the screen; [startMatch] starts each new match.
  const LinesScreen({super.key, required this.startMatch});

  /// Starts a match shown on the view it is given; `main` builds it.
  final Future<
    MatchPresenter<
      lines.Color,
      PlacePiece,
      LinesState,
      GameSession<lines.Color, PlacePiece, LinesState>,
      LinesViewModel
    >
  >
  Function(IMatchView<LinesViewModel> view)
  startMatch;

  @override
  State<LinesScreen> createState() => _LinesScreenState();
}

final class _LinesScreenState extends State<LinesScreen>
    implements IMatchView<LinesViewModel> {
  late Future<
    MatchPresenter<
      lines.Color,
      PlacePiece,
      LinesState,
      GameSession<lines.Color, PlacePiece, LinesState>,
      LinesViewModel
    >
  >
  _match;

  /// The last view model the presenter showed; set before [_match]
  /// completes, because starting a match shows it.
  late LinesViewModel _shown;

  /// The phase last shown, so the end of a match opens its screen once.
  MatchPhase _phase = MatchPhase.menu;

  final GlobalKey _boardKey = GlobalKey();

  static Color _colorOf(lines.Color color) => switch (color) {
    lines.Color.red => Colors.red,
    lines.Color.orange => Colors.orange,
    lines.Color.yellow => Colors.amber,
    lines.Color.green => Colors.green,
    lines.Color.blue => Colors.blue,
    lines.Color.purple => Colors.purple,
  };

  @override
  void initState() {
    super.initState();
    _match = widget.startMatch(this);
  }

  @override
  void show(LinesViewModel viewModel) {
    if (!mounted) return;
    final changed = viewModel.phase != _phase;
    setState(() {
      _shown = viewModel;
      _phase = viewModel.phase;
    });
    if (changed) _openEndOf(viewModel.phase, viewModel.score);
  }

  /// Opens the victory or defeat screen when [phase] ends the match.
  void _openEndOf(MatchPhase phase, int score) => openMatchEnd(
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
    appBar: AppBar(title: const Text('Hexa Lines')),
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
      lines.Color,
      PlacePiece,
      LinesState,
      GameSession<lines.Color, PlacePiece, LinesState>,
      LinesViewModel
    >
    presenter,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final bounds = BoardPainter.boundsOf(_shown.cells);
      final scale = min(
        constraints.maxWidth * BoardPainter.widthShare / bounds.width,
        constraints.maxHeight * 0.6 / bounds.height,
      );
      return Column(
        children: [
          _header(presenter),
          DragTarget<int>(
            key: const Key('board'),
            onAcceptWithDetails: (details) =>
                _drop(presenter, details, bounds, scale),
            builder: (context, _, _) => CustomPaint(
              painter: BoardPainter(
                cells: _shown.cells,
                fillOf: _fillOf,
                scale: scale,
                topLeft: bounds.topLeft,
              ),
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
          const SizedBox(height: 24),
          // The tray takes the height left under the board, so on a short
          // screen its squares shrink instead of overflowing.
          Flexible(child: _tray(scale)),
        ],
      );
    },
  );

  Widget _header(
    MatchPresenter<
      lines.Color,
      PlacePiece,
      LinesState,
      GameSession<lines.Color, PlacePiece, LinesState>,
      LinesViewModel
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
          MatchPhase.playing => IconButton(
            key: const Key('pause'),
            icon: const Icon(Icons.pause),
            onPressed: presenter.pause,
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
            child: const Text('Game over: new game'),
          ),
        },
      ],
    ),
  );

  /// The largest side, in pixels, of the square each tray piece is drawn in.
  static const double _slotSide = 140;

  /// The tray: each slot takes an equal share of the width and keeps the
  /// same square whether it holds a piece or not, so a piece leaving the
  /// tray never moves the others. The whole square is the piece's handle.
  Widget _tray(double boardScale) => Row(
    children: [
      for (var slot = 0; slot < _shown.tray.length; slot++)
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _slotSide),
              child: AspectRatio(
                aspectRatio: 1,
                child:
                    _shown.usedSlots.contains(slot) ||
                        _shown.phase != MatchPhase.playing
                    ? SizedBox(key: Key('tray-slot-$slot-unavailable'))
                    : DraggablePiece(
                        key: Key('tray-slot-$slot'),
                        piece: _shown.tray[slot],
                        slot: slot,
                        color: _colorOf(_shown.tray[slot].fill),
                        traySize: boardScale * 0.5,
                        boardScale: boardScale,
                      ),
              ),
            ),
          ),
        ),
    ],
  );

  Color _fillOf(ICoord cell) => switch (_shown.fills[cell]) {
    final color? => _colorOf(color),
    null => Colors.grey.shade300,
  };

  /// Plays the dropped piece where its first footprint cell landed. A drop
  /// before the board has been laid out lands nowhere and plays nothing.
  void _drop(
    MatchPresenter<
      lines.Color,
      PlacePiece,
      LinesState,
      GameSession<lines.Color, PlacePiece, LinesState>,
      LinesViewModel
    >
    presenter,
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
      if (cell.contains(point)) {
        presenter.play(PlacePiece(slot, cell.coord - piece.cells.first.coord));
        return;
      }
    }
  }

  void _newGame() => setState(() => _match = widget.startMatch(this));
}
