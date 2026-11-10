import 'i_match_action.dart';

/// Puts the last taken-back move back.
final class RedoMove implements IMatchAction<Never> {
  /// Creates the action.
  const RedoMove();

  @override
  String toString() => 'RedoMove';
}
