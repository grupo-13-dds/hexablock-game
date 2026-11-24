import 'package:domain/capabilities/i_pausable.dart';
import 'package:domain/engine/action_result.dart';

import '../i_use_case.dart';

/// Resumes a paused match and its clock, and gives back whether the match
/// allowed it.
///
/// It depends on `IPausable` alone (Interface Segregation), so one class
/// resumes a match of any variant. The match decides: only its paused phase
/// accepts a resume.
final class ResumeGameUseCase implements IUseCase<IPausable, ActionResult> {
  /// Creates the use case.
  const ResumeGameUseCase();

  @override
  Future<ActionResult> execute(IPausable input) async => input.resume();
}
