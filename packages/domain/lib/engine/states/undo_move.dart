import 'i_match_action.dart';

/// Takes the last move back.
final class UndoMove implements IMatchAction<Never> {
  /// Creates the action.
  const UndoMove();

  @override
  String toString() => 'UndoMove';
}
