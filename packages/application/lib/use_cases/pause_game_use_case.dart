import 'package:domain/capabilities/i_pausable.dart';
import 'package:domain/engine/action_result.dart';

import '../i_use_case.dart';

/// Pauses a match and its clock, and gives back whether the match allowed
/// it.
///
/// It depends on `IPausable` alone (Interface Segregation), which every
/// session has, so one class pauses a match of any variant. The match
/// decides: only its playing phase accepts a pause.
final class PauseGameUseCase implements IUseCase<IPausable, ActionResult> {
  /// Creates the use case.
  const PauseGameUseCase();

  @override
  Future<ActionResult> execute(IPausable input) async => input.pause();
}
