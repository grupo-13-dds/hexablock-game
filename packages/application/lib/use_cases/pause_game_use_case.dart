import 'package:domain/capabilities/i_pausable.dart';
import 'package:domain/engine/action_result.dart';

import '../i_use_case.dart';
import '../ports/i_active_match.dart';
import 'current_match_request.dart';

/// Pauses the active match and its clock, and gives back whether the match
/// allowed it.
///
/// It depends on `IPausable` alone (Interface Segregation), which every
/// session has, so one class pauses a match of any variant. The match
/// decides: only its playing phase accepts a pause.
final class PauseGameUseCase
    implements IUseCase<CurrentMatchRequest, ActionResult> {
  /// Creates the use case, pausing the match [_match] holds.
  const PauseGameUseCase(this._match);

  final IActiveMatch<IPausable> _match;

  @override
  Future<ActionResult> execute(CurrentMatchRequest input) async =>
      _match.current.pause();
}
