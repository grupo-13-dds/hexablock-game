import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/engine/action_result.dart';

import '../i_use_case.dart';
import '../ports/i_active_match.dart';
import 'current_match_request.dart';

/// Puts the last taken-back move of the active match back and gives back
/// whether the match allowed it.
///
/// Like `UndoMoveUseCase`, it depends on `IUndoable` alone (Interface
/// Segregation), so giving it Lines' slot does not compile (§3.2). The
/// match decides: only its playing phase accepts a redo, and it announces
/// it.
final class RedoMoveUseCase
    implements IUseCase<CurrentMatchRequest, ActionResult> {
  /// Creates the use case, redoing in the match [_match] holds.
  const RedoMoveUseCase(this._match);

  final IActiveMatch<IUndoable> _match;

  @override
  Future<ActionResult> execute(CurrentMatchRequest input) async =>
      _match.current.redo();
}
