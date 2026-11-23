import '../../engine/events/i_domain_event.dart';
import '../../engine/i_outcome.dart';
import '../../engine/lost.dart';
import '../../engine/still_playing.dart';
import '../../engine/turn_template.dart';
import '../../engine/action_result.dart';
import '../../geometry/i_axis.dart';
import '../../geometry/i_coord.dart';
import '../../shared/piece.dart';
import 'color.dart';
import 'lines_cleared.dart';
import 'lines_state.dart';
import 'lines_turn.dart';
import '../../shared/piece_placed.dart';
import 'place_piece.dart';
import 'tray_refilled.dart';

/// The rules of Hexa Lines: place a tray piece, clear the complete lines on
/// the three axes, deal a new tray when it empties, lose when nothing fits.
///
/// Template Method pattern: a concrete [TurnTemplate] that fills in validate,
/// apply, resolve, replenish and evaluate; the template scores with the injected policy,
/// so no points logic lives here. Strategy pattern: a concrete `IGameRules`,
/// with the scoring policy injected. The piece source and the generator that
/// deal the trays are the state's own.
final class LinesRules extends TurnTemplate<Color, PlacePiece, LinesState> {
  /// How many pieces the tray offers at once; the assignment fixes it at 3.
  static const int traySize = 3;

  /// Creates the rules, clearing the complete lines along [_axes] and
  /// scoring with [scoring].
  LinesRules(super.scoring, this._axes);

  /// The axes of the board's grid: a line along any of them clears.
  final List<IAxis> _axes;

  @override
  ActionResult validate(LinesState state, PlacePiece move) {
    if (!state.tray.holds(move.slot)) {
      return ActionResult.rejected('slot ${move.slot} is not in the tray');
    }
    if (state.tray.isUsed(move.slot)) {
      return ActionResult.rejected('slot ${move.slot} was already used');
    }
    for (final coord in state.tray[move.slot].cellsAt(move.anchor)) {
      if (!state.board.contains(coord)) {
        return ActionResult.rejected('$coord is outside the board');
      }
      if (!state.board.isEmpty(coord)) {
        return ActionResult.rejected('$coord is already filled');
      }
    }
    return const ActionResult.accepted();
  }

  @override
  void apply(LinesState state, PlacePiece move, List<IDomainEvent> events) {
    final piece = state.tray[move.slot];
    final cells = piece.cellsAt(move.anchor).toList();
    for (final coord in cells) {
      state.board.place(coord, piece.fill);
    }
    state.tray.use(move.slot);
    state.lastTurn = LinesTurn(cellsPlaced: cells.length);
    events.add(PiecePlaced(move.slot, cells));
  }

  /// Deals a new tray once every slot has been played (LIN-02).
  @override
  void replenish(LinesState state, List<IDomainEvent> events) {
    if (!state.tray.isSpent) return;
    for (var slot = 0; slot < state.tray.length; slot++) {
      state.tray.refill(slot, state.pieces.next(state.random));
    }
    events.add(const TrayRefilled());
  }

  @override
  void resolve(LinesState state, List<IDomainEvent> events) {
    var lineCount = 0;
    final cleared = <ICoord>{};
    final lines = state.board.axisLines(_axes);
    while (lines.hasNext()) {
      final line = lines.next();
      if (line.every((at) => !state.board.isEmpty(at))) {
        lineCount++;
        cleared.addAll(line);
      }
    }
    if (lineCount == 0) {
      state.streak = 0;
      return;
    }
    cleared.forEach(state.board.remove);
    state.streak++;
    state.lastTurn = LinesTurn(
      cellsPlaced: state.lastTurn.cellsPlaced,
      linesCleared: lineCount,
    );
    events.add(LinesCleared(lineCount, cleared.toList()));
  }

  @override
  IOutcome evaluate(LinesState state) {
    for (var slot = 0; slot < state.tray.length; slot++) {
      if (state.tray.isUsed(slot)) continue;
      if (_fitsSomewhere(state, state.tray[slot])) return const StillPlaying();
    }
    return const Lost();
  }

  bool _fitsSomewhere(LinesState state, Piece<Color> piece) {
    // Same predicate as validate: every footprint cell lands on an empty cell.
    // Any fit covers some empty cell with some footprint cell, so the anchors
    // to try are an empty cell minus a footprint cell (the anchor itself may
    // lie outside the outline).
    final empty = state.board.emptyCoords;
    for (final offset in piece.footprint.cells) {
      for (final cell in empty) {
        final anchor = cell - offset;
        if (piece.cellsAt(anchor).every(state.board.isEmpty)) return true;
      }
    }
    return false;
  }
}
