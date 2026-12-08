import '../../engine/game_result.dart';
import '../../engine/level_id.dart';
import '../../engine/i_outcome.dart';
import '../../engine/won.dart';
import '../../engine/still_playing.dart';
import '../../engine/turn_template.dart';
import '../../engine/action_result.dart';
import '../../shared/piece.dart';
import 'events/fit_piece_placed.dart';
import 'events/fit_slot_refilled.dart';
import 'events/i_fit_event.dart';
import 'fit_placement.dart';
import 'fit_state.dart';
import 'piece_id.dart';

/// The rules of Hexa Fit: place a tray piece, turned as the player chose,
/// exactly inside the figure; win when every piece is placed. Every piece is
/// offered at once (FIT-04), so a placed piece leaves its slot empty. A level
/// cannot be lost.
///
/// Template Method pattern: a concrete [TurnTemplate] that fills in validate,
/// apply, replenish and evaluate. There is nothing to resolve, and the template scores
/// with the injected policy, so no points logic lives here. Strategy pattern:
/// a concrete `IGameRules`, with the scoring policy injected.
final class FitRules
    extends TurnTemplate<PieceId, FitPlacement, FitState, IFitEvent> {
  /// Creates the rules of the level [_levelId], scoring with `scoring`. A
  /// tray smaller than the level's pieces would refill from the state's own
  /// piece source ([replenish]).
  FitRules(super.scoring, this._levelId);

  final LevelId _levelId;

  @override
  ActionResult validate(FitState state, FitPlacement move) {
    if (!state.tray.holds(move.slot)) {
      return ActionResult.rejected('slot ${move.slot} is not in the tray');
    }
    if (state.tray.isUsed(move.slot)) {
      return ActionResult.rejected('slot ${move.slot} is empty');
    }
    final piece = _turned(state.tray[move.slot], move);
    for (final coord in piece.cellsAt(move.anchor)) {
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
  void apply(FitState state, FitPlacement move, List<IFitEvent> events) {
    final piece = _turned(state.tray[move.slot], move);
    final cells = piece.cellsAt(move.anchor).toList();
    for (final coord in cells) {
      state.board.place(coord, piece.fill);
    }
    state.tray.use(move.slot);
    events.add(FitPiecePlaced(move.slot, cells, piece.fill));
  }

  /// Refills each played slot with the level's next piece, while the level
  /// has pieces left; a slot with nothing to refill it stays empty. A level
  /// offers its whole set at once (FIT-04), so its slots stay empty: this
  /// only refills a tray smaller than its piece list.
  @override
  void replenish(FitState state, List<IFitEvent> events) {
    for (final slot in state.tray.usedSlots.toList()..sort()) {
      if (state.pieces.isExhausted) return;
      state.tray.refill(slot, state.pieces.next(state.random));
      events.add(FitSlotRefilled(slot));
    }
  }

  @override
  IOutcome evaluate(FitState state) =>
      state.isComplete ? const Won() : const StillPlaying();

  /// The level's result: its id, and its score, which is its stars (FIT-14):
  /// 0 until the winning turn earns them.
  @override
  GameResult conclude(FitState state, Duration elapsed, {required bool won}) =>
      GameResult(state.score, won, elapsed, levelId: _levelId);

  static Piece<PieceId> _turned(Piece<PieceId> piece, FitPlacement move) =>
      move.rotation == 0 ? piece : piece.rotated(move.rotation);
}
