import '../../contracts/i_random_source.dart';
import '../../engine/events/i_domain_event.dart';
import '../../engine/outcome.dart';
import '../../engine/turn_template.dart';
import '../../engine/validation.dart';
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
/// apply and evaluate. There is nothing to resolve, and the template scores
/// with the injected policy, so no points logic lives here. Strategy pattern:
/// a concrete `IGameRules`, with the scoring policy injected.
final class FitRules extends TurnTemplate<PieceId, FitPlacement, FitState> {
  /// How many pieces are offered at once (FIT-04).
  static const int traySize = 3;

  /// Creates the rules, scoring with `scoring` and refilling the tray with
  /// [_random] as the generator.
  FitRules(super.scoring, this._random);

  /// The engine's generator, handed to the piece source on each refill. Fit's
  /// fixed source draws nothing from it.
  final IRandomSource _random;

  @override
  Validation validate(FitState state, FitPlacement move) {
    if (move.slot < 0 || move.slot >= state.tray.length) {
      return Validation.rejected('slot ${move.slot} is not in the tray');
    }
    if (state.usedSlots.contains(move.slot)) {
      return Validation.rejected('slot ${move.slot} is empty');
    }
    final piece = _turned(state.tray[move.slot], move);
    for (final coord in piece.cellsAt(move.anchor)) {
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
  void apply(FitState state, FitPlacement move, List<IDomainEvent> events) {
    final piece = _turned(state.tray[move.slot], move);
    final cells = piece.cellsAt(move.anchor).toList();
    for (final coord in cells) {
      state.board.place(coord, piece.fill);
    }
    if (state.pieces.isExhausted) {
      state.usedSlots.add(move.slot);
    } else {
      state.tray[move.slot] = state.pieces.next(_random);
    }
    events.add(FitPiecePlaced(move.slot, cells));
  }

  @override
  Outcome evaluate(FitState state) =>
      state.isComplete ? Outcome.won : Outcome.playing;

  static Piece<PieceId> _turned(Piece<PieceId> piece, FitPlacement move) =>
      move.rotation == 0 ? piece : piece.rotated(move.rotation);
}
