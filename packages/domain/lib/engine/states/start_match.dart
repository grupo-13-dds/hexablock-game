import 'i_match_action.dart';

/// Starts the match.
final class StartMatch implements IMatchAction<Never> {
  /// Creates the action.
  const StartMatch();

  @override
  String toString() => 'StartMatch';
}
