import '../../contracts/i_random_source.dart';
import '../../engine/events/i_domain_event.dart';
import '../../engine/outcome.dart';
import '../../engine/turn_template.dart';
import '../../engine/validation.dart';
import '../../geometry/i_axis.dart';
import '../../geometry/i_coord.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/i_scoring_policy.dart';
import '../../shared/piece.dart';
import 'color.dart';
import 'lines_cleared.dart';
import 'lines_state.dart';
import 'piece_placed.dart';
import 'place_piece.dart';
import 'tray_refilled.dart';

/// The rules of Hexa Lines: place a tray piece, clear the complete lines on
/// the three axes, deal a new tray when it empties, lose when nothing fits.
///
/// Template Method pattern: a concrete [TurnTemplate] that fills in validate,
/// apply, resolve and evaluate; the template scores with the injected policy,
/// so no points logic lives here. Strategy pattern: a concrete `IGameRules`,
/// with the piece source and the scoring policy injected.
final class LinesRules extends TurnTemplate<Color, PlacePiece, LinesState> {
  /// How many pieces the tray offers at once; the assignment fixes it at 3.
  static const int traySize = 3;

  /// The multiplier the streak bonus applies to a turn's points.
  static const int streakFactor = 2;

  /// The streak length from which the streak multiplier applies.
  static const int streakThreshold = 2;

  /// Creates the rules, dealing new trays from [_pieces] with [_random],
  /// clearing the complete lines along [_axes] and scoring with [scoring].
  LinesRules(
    this._pieces,
    IScoringPolicy<LinesState> scoring,
    this._random,
    this._axes,
  ) : super(scoring);

  /// The axes of the board's grid: a line along any of them clears.
  final List<IAxis> _axes;

  final IPieceSource<Piece<Color>> _pieces;

  /// The engine's generator: the engine restores it in place on undo and
  /// redo, so this reference stays valid.
  final IRandomSource _random;

  @override
  Validation validate(LinesState state, PlacePiece move) {
    if (move.slot < 0 || move.slot >= state.tray.length) {
      return Validation.rejected('slot ${move.slot} is not in the tray');
    }
    if (state.usedSlots.contains(move.slot)) {
      return Validation.rejected('slot ${move.slot} was already used');
    }
    for (final coord in state.tray[move.slot].cellsAt(move.anchor)) {
      if (!state.board.contains(coord)) {
        return Validation.rejected('$coord is outside the board');
      }
      if (!state.board.isEmpty(coord)) {
        return Validation.rejected('$coord is already filled');
      }
    }
    return const Validation.accepted();
  }

  @override
  void apply(LinesState state, PlacePiece move, List<IDomainEvent> events) {
    final piece = state.tray[move.slot];
    final cells = piece.cellsAt(move.anchor).toList();
    for (final coord in cells) {
      state.board.place(coord, piece.fill);
    }
    state.usedSlots.add(move.slot);
    events.add(PiecePlaced(move.slot, cells));
    if (state.usedSlots.length == state.tray.length) {
      for (var i = 0; i < state.tray.length; i++) {
        state.tray[i] = _pieces.next(_random);
      }
      state.usedSlots.clear();
      events.add(const TrayRefilled());
    }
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
    events.add(LinesCleared(lineCount, cleared.toList()));
  }

  @override
  Outcome evaluate(LinesState state) {
    for (var slot = 0; slot < state.tray.length; slot++) {
      if (state.usedSlots.contains(slot)) continue;
      if (_fitsSomewhere(state, state.tray[slot])) return Outcome.playing;
    }
    return Outcome.lost;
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
