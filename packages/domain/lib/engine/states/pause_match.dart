import 'i_match_action.dart';

/// Pauses the match.
final class PauseMatch implements IMatchAction<Never> {
  /// Creates the action.
  const PauseMatch();

  @override
  String toString() => 'PauseMatch';
}
