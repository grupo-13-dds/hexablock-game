import '../engine/action_result.dart';

/// The capability of taking moves back and putting them back again.
///
/// Interface Segregation: only a match that offers undo has it. The
/// assignment's example (§3.2) holds by type: `UndoableGameSession` (Fit,
/// Merge) implements it, and `GameSession` (Lines, which has no undo,
/// LIN-10) does not, so the outer layers cannot even ask a Lines match for
/// an undo. Undo and redo are requests, like a move: the session sends them
/// to its current match state, so they follow the match's rules (only
/// playing accepts them) and are announced. The history that keeps the
/// moves (`ICommandHistory`) is the session's own and is not this
/// capability.
abstract interface class IUndoable {
  /// Takes the last move back. Gives back whether the match accepted the
  /// request in its phase and, if not, the reason.
  ActionResult undo();

  /// Puts the last taken-back move back.
  ActionResult redo();

  /// Whether there is a move to take back. The UI combines it with the
  /// phase to enable its undo button: only playing accepts an undo.
  bool get canUndo;

  /// Whether there is a taken-back move to put back. The UI combines it with
  /// the phase to enable its redo button: only playing accepts a redo.
  bool get canRedo;
}
