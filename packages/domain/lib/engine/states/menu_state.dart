import '../outcome.dart';
import 'i_match_state.dart';
import 'playing_state.dart';

/// The match is set up but has not started.
///
/// State pattern: a concrete state. Only [start] leads anywhere.
final class MenuState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state.
  const MenuState();

  @override
  String get name => 'menu';

  @override
  String get refusalReason => 'the match has not started';

  @override
  bool get allowsUndo => false;

  @override
  IMatchState<TMove> start() => PlayingState<TMove>();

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
