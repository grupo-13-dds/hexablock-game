import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/engine/action_result.dart';

import '../i_use_case.dart';
import '../ports/i_active_match.dart';
import 'current_match_request.dart';

/// Takes the last move of the active match back and gives back whether the
/// match allowed it.
///
/// It depends on `IUndoable` alone (Interface Segregation), so it can only
/// be given the slot of a match that can undo: Fit's and Merge's sessions
/// are `IUndoable`, and Lines' session is not, so giving it Lines' slot
/// does not compile (§3.2). The match decides: only its playing phase
/// accepts an undo, and it announces it.
final class UndoMoveUseCase
    implements IUseCase<CurrentMatchRequest, ActionResult> {
  /// Creates the use case, undoing in the match [_match] holds.
  const UndoMoveUseCase(this._match);

  final IActiveMatch<IUndoable> _match;

  @override
  Future<ActionResult> execute(CurrentMatchRequest input) async =>
      _match.current.undo();
}
