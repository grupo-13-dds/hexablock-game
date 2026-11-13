import '../../engine/events/i_domain_event.dart';
import '../../engine/game_result.dart';
import '../../engine/level_id.dart';
import '../../engine/outcome.dart';
import '../../engine/turn_template.dart';
import '../../engine/action_result.dart';
import '../../shared/piece.dart';
import 'fit_piece_placed.dart';
import 'fit_placement.dart';
import 'fit_state.dart';
import 'piece_id.dart';

/// The rules of Hexa Fit: place a tray piece, turned as the player chose,
/// exactly inside the figure; refill its slot; win when every piece is placed.
/// A level cannot be lost.
///
/// Template Method pattern: a concrete [TurnTemplate] that fills in validate,
/// apply, replenish and evaluate. There is nothing to resolve, and the template scores
/// with the injected policy, so no points logic lives here. Strategy pattern:
/// a concrete `IGameRules`, with the scoring policy injected.
final class FitRules extends TurnTemplate<PieceId, FitPlacement, FitState> {
  /// How many pieces are offered at once (FIT-04).
  static const int traySize = 3;

  /// Creates the rules of the level [_levelId], scoring with `scoring`. The
  /// tray refills from the state's own piece source.
  FitRules(super.scoring, this._levelId);

  final LevelId _levelId;

  @override
  ActionResult validate(FitState state, FitPlacement move) {
    if (move.slot < 0 || move.slot >= state.tray.length) {
      return ActionResult.rejected('slot ${move.slot} is not in the tray');
    }
    if (state.usedSlots.contains(move.slot)) {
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
  void apply(FitState state, FitPlacement move, List<IDomainEvent> events) {
    final piece = _turned(state.tray[move.slot], move);
    final cells = piece.cellsAt(move.anchor).toList();
    for (final coord in cells) {
      state.board.place(coord, piece.fill);
    }
    state.usedSlots.add(move.slot);
    events.add(FitPiecePlaced(move.slot, cells));
  }

  /// Refills each played slot with the level's next piece, while the level
  /// has pieces left (FIT-04); a slot with nothing to refill it stays empty.
  @override
  void replenish(FitState state, List<IDomainEvent> events) {
    for (final slot in state.usedSlots.toList()..sort()) {
      if (state.pieces.isExhausted) return;
      state.tray[slot] = state.pieces.next(state.random);
      state.usedSlots.remove(slot);
    }
  }

  @override
  Outcome evaluate(FitState state) =>
      state.isComplete ? Outcome.won : Outcome.playing;

  /// The level's result: its id and, once won, its stars, which are its
  /// score (FIT-14).
  @override
  GameResult conclude(FitState state, Duration elapsed) {
    final won = evaluate(state) == Outcome.won;
    return GameResult(
      state.score,
      won,
      elapsed,
      levelId: _levelId,
      stars: won ? state.score : 0,
    );
  }

  static Piece<PieceId> _turned(Piece<PieceId> piece, FitPlacement move) =>
      move.rotation == 0 ? piece : piece.rotated(move.rotation);
}
