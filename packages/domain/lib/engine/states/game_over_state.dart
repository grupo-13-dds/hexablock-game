import '../outcome.dart';
import 'i_match_state.dart';
import 'playing_state.dart';

/// The match was lost; only an undo can bring it back.
///
/// State pattern: a concrete state. [allowsUndo] is true and [afterUndo]
/// returns to `PlayingState`.
final class GameOverState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state.
  const GameOverState();

  @override
  String get name => 'game over';

  @override
  String get refusalReason => 'the match is over';

  @override
  bool get allowsUndo => true;

  @override
  IMatchState<TMove> start() => this;

  @override
  IMatchState<TMove>? beginTurn() => null;

  @override
  IMatchState<TMove> endTurn(Outcome outcome) => this;

  @override
  IMatchState<TMove> pause() => this;

  @override
  IMatchState<TMove> resume() => this;

  @override
  IMatchState<TMove> afterUndo() => PlayingState<TMove>();
}
