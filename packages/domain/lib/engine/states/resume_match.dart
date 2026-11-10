import 'i_match_action.dart';

/// Resumes a paused match.
final class ResumeMatch implements IMatchAction<Never> {
  /// Creates the action.
  const ResumeMatch();

  @override
  String toString() => 'ResumeMatch';
}
