import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/engine/action_result.dart';

import '../i_use_case.dart';

/// Takes the last move of a match back and gives back whether the match
/// allowed it.
///
/// It depends on `IUndoable` alone (Interface Segregation), so it can only
/// be given a match that can undo: Fit's and Merge's sessions are
/// `IUndoable`, and Lines' session is not, so handing it a Lines match does
/// not compile (§3.2). The match decides: only its playing phase accepts an
/// undo, and it announces it.
final class UndoMoveUseCase implements IUseCase<IUndoable, ActionResult> {
  /// Creates the use case.
  const UndoMoveUseCase();

  @override
  Future<ActionResult> execute(IUndoable input) async => input.undo();
}
