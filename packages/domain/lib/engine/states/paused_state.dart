import '../outcome.dart';
import 'i_match_state.dart';
import 'playing_state.dart';

/// The match is paused and its clock stopped.
///
/// State pattern: a concrete state. Only [resume] leads anywhere.
final class PausedState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state.
  const PausedState();

  @override
  String get name => 'paused';

  @override
  String get refusalReason => 'the match is paused';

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
  IMatchState<TMove> resume() => PlayingState<TMove>();

  @override
  IMatchState<TMove> afterUndo() => this;
}
