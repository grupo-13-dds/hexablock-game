import 'package:domain/board/board.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/i_grid_geometry.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/shared/i_game_variant_factory.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/shared/piece_tray.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/lines_turn.dart';
import 'package:domain/variants/lines/place_piece.dart';

import 'i_saved_match_json_mapper.dart';

/// Hexa Lines' saved-match format: its state and its move as JSON.
///
/// Strategy pattern: a concrete strategy of [ISavedMatchJsonMapper]. A
/// state is its placed cells (`[q, r, color]`), its tray (each piece's
/// cells and color, and the used slots), its generator's seed and step, its
/// score, streak and last turn. Its piece source is the factory's: Lines'
/// holds no position of its own, every draw comes from the generator. The
/// generator comes back as the one the factory makes, moved to the saved
/// step with `at`, so the mapper never names a concrete generator. Lines
/// has no undo, so its saved matches hold no move; the move format is here
/// because every mapper reads and writes both.
final class LinesSavedMatchJsonMapper
    implements ISavedMatchJsonMapper<PlacePiece, LinesState> {
  /// Creates the mapper that rebuilds states from [_factory]'s products on
  /// the grid of [_geometry].
  LinesSavedMatchJsonMapper(this._factory, this._geometry);

  final IGameVariantFactory<
    PieceColor,
    PlacePiece,
    Piece<PieceColor>,
    LinesState,
    ILinesEvent,
    GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
  >
  _factory;
  final IGridGeometry _geometry;

  @override
  int get version => 1;

  @override
  Map<String, Object?> stateToJson(LinesState state) => {
    'board': [
      for (final coord in state.board.outline.cells)
        if (!state.board.isEmpty(coord))
          [...coord.components, state.board.at(coord).name],
    ],
    'tray': [
      for (final piece in state.tray.pieces)
        {
          'cells': [for (final cell in piece.footprint.cells) cell.components],
          'color': piece.fill.name,
        },
    ],
    'used': [...state.tray.usedSlots],
    'random': {'seed': state.random.seed, 'step': state.random.step},
    'score': state.score,
    'streak': state.streak,
    'lastTurn': {
      'cellsPlaced': state.lastTurn.cellsPlaced,
      'linesCleared': state.lastTurn.linesCleared,
    },
  };

  @override
  LinesState stateFromJson(Map<String, Object?> json) => switch (json) {
    {
      'board': final List<Object?> cells,
      'tray': final List<Object?> tray,
      'used': final List<Object?> used,
      'random': {'seed': final int seed, 'step': final int step},
      'score': final int score,
      'streak': final int streak,
      'lastTurn': {
        'cellsPlaced': final int cellsPlaced,
        'linesCleared': final int linesCleared,
      },
    } =>
      _state(
        cells: cells,
        tray: tray,
        used: used,
        seed: seed,
        step: step,
        score: score,
        streak: streak,
        lastTurn: LinesTurn(
          cellsPlaced: cellsPlaced,
          linesCleared: linesCleared,
        ),
      ),
    _ => throw FormatException('not a Lines state', json),
  };

  @override
  Map<String, Object?> moveToJson(PlacePiece move) => {
    'slot': move.slot,
    'anchor': move.anchor.components,
  };

  @override
  PlacePiece moveFromJson(Map<String, Object?> json) => switch (json) {
    {'slot': final int slot, 'anchor': [final int q, final int r]} =>
      PlacePiece(slot, _geometry.cellAt(q, r)),
    _ => throw FormatException('not a Lines move', json),
  };

  /// A state with the saved board, tray and generator, its numbers at zero.
  LinesState _state({
    required List<Object?> cells,
    required List<Object?> tray,
    required List<Object?> used,
    required int seed,
    required int step,
    required int score,
    required int streak,
    required LinesTurn lastTurn,
  }) {
    final fresh = _factory.createInitialState(
      _factory.createBoardBuilder().build(),
      _factory.createPieceSource(),
      seed,
    );
    return LinesState(
      board: _board(cells),
      tray: PieceTray<Piece<PieceColor>>(
        [for (final piece in tray) _piece(piece)],
        used: {for (final slot in used) _int(slot, 'a used slot')},
      ),
      pieces: fresh.pieces,
      random: fresh.random.at(seed: seed, step: step),
      score: score,
      streak: streak,
      lastTurn: lastTurn,
    );
  }

  /// The factory's empty board with the saved cells placed on it.
  Board<PieceColor> _board(List<Object?> cells) {
    final board = _factory.createBoardBuilder().build();
    for (final cell in cells) {
      switch (cell) {
        case [final int q, final int r, final String color]:
          final coord = _geometry.cellAt(q, r);
          if (!board.contains(coord)) {
            throw FormatException('a saved cell is off the board', cell);
          }
          board.place(coord, _color(color));
        default:
          throw FormatException('a board cell must be [q, r, color]', cell);
      }
    }
    return board;
  }

  Piece<PieceColor> _piece(Object? json) => switch (json) {
    {'cells': final List<Object?> cells, 'color': final String color}
        when cells.isNotEmpty =>
      Piece<PieceColor>(
        ShapeComposite([for (final cell in cells) ShapeCell(_coord(cell))]),
        _color(color),
      ),
    _ => throw FormatException(
      'a tray piece must have cells and a color',
      json,
    ),
  };

  ICoord _coord(Object? json) => switch (json) {
    [final int q, final int r] => _geometry.cellAt(q, r),
    _ => throw FormatException('a cell must be [q, r]', json),
  };

  PieceColor _color(String name) => PieceColor.values.firstWhere(
    (color) => color.name == name,
    orElse: () => throw FormatException('not a Lines color', name),
  );

  int _int(Object? json, String what) => switch (json) {
    final int value => value,
    _ => throw FormatException('$what must be a whole number', json),
  };
}
