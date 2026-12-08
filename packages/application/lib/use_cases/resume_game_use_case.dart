import 'package:domain/capabilities/i_pausable.dart';
import 'package:domain/engine/action_result.dart';

import '../i_use_case.dart';
import '../ports/i_active_match.dart';
import 'current_match_request.dart';

/// Resumes the paused active match and its clock, and gives back whether
/// the match allowed it.
///
/// It depends on `IPausable` alone (Interface Segregation), so one class
/// resumes a match of any variant. The match decides: its paused state
/// accepts a resume, and so does a Merge victory the player may keep
/// playing (`ContinuableVictoryState`, MRG-08); every other state refuses
/// it.
final class ResumeGameUseCase
    implements IUseCase<CurrentMatchRequest, ActionResult> {
  /// Creates the use case, resuming the match [_match] holds.
  const ResumeGameUseCase(this._match);

  final IActiveMatch<IPausable> _match;

  @override
  Future<ActionResult> execute(CurrentMatchRequest input) async =>
      _match.current.resume();
}
