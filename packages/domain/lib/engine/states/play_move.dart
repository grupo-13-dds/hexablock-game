import 'i_match_action.dart';

/// Plays [move].
final class PlayMove<TMove> implements IMatchAction<TMove> {
  /// Creates the action that plays [move].
  const PlayMove(this.move);

  /// The move to play.
  final TMove move;

  @override
  String toString() => 'PlayMove';
}
