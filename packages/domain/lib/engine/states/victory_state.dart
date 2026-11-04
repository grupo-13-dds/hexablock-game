import '../outcome.dart';
import 'i_match_state.dart';

/// The match was won; nothing more can be done.
///
/// State pattern: a concrete state that refuses every action.
final class VictoryState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state.
  const VictoryState();

  @override
  String get name => 'victory';

  @override
  String get refusalReason => 'the match is over';

  @override
  bool get allowsUndo => false;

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
  IMatchState<TMove> afterUndo() => this;
}
