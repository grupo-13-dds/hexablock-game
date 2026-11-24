import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/engine/action_result.dart';

import '../i_use_case.dart';

/// Puts the last taken-back move of a match back and gives back whether the
/// match allowed it.
///
/// Like `UndoMoveUseCase`, it depends on `IUndoable` alone (Interface
/// Segregation), so handing it a Lines match does not compile (§3.2). The
/// match decides: only its playing phase accepts a redo, and it announces it.
final class RedoMoveUseCase implements IUseCase<IUndoable, ActionResult> {
  /// Creates the use case.
  const RedoMoveUseCase();

  @override
  Future<ActionResult> execute(IUndoable input) async => input.redo();
}
