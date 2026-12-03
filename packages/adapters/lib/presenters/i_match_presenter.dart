import 'package:application/i_use_case.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:domain/engine/action_result.dart';

import 'i_match_controls.dart';

/// A match's presenter as the controls built on it see it: everything
/// [IMatchControls] offers, plus a way to run one more use case on the
/// active match and show the result.
///
/// Dependency Inversion and Interface Segregation: `UndoControls` holds
/// this, not the concrete `MatchPresenter`, and a screen never sees it, so
/// only the controls of a game that can undo reach [apply]. `MatchPresenter`
/// implements it for every game.
///
/// [TInput] is what the game's screen sends: `LinesInput`, `MergeInput`,
/// `FitInput`.
abstract interface class IMatchPresenter<TInput>
    implements IMatchControls<TInput> {
  /// Runs [action] on the active match and shows the new view model when
  /// the match accepts it; gives back the match's answer.
  Future<ActionResult> apply(
    IUseCase<CurrentMatchRequest, ActionResult> action,
  );
}
