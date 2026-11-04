import '../outcome.dart';
import 'game_over_state.dart';
import 'i_match_state.dart';
import 'playing_state.dart';
import 'victory_state.dart';

/// The rules are running a turn; nothing else can be done meanwhile.
///
/// State pattern: a concrete state. [endTurn] lands on the state the outcome
/// calls for; every other action is refused, so nothing re-enters the turn.
final class ResolvingState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state.
  const ResolvingState();

  @override
  String get name => 'resolving';

  @override
  String get refusalReason => 'a turn is being resolved';

  @override
  bool get allowsUndo => false;

  @override
  IMatchState<TMove> start() => this;

  @override
  IMatchState<TMove>? beginTurn() => null;

  @override
  IMatchState<TMove> endTurn(Outcome outcome) => switch (outcome) {
    Outcome.playing => PlayingState<TMove>(),
    Outcome.won => VictoryState<TMove>(),
    Outcome.lost => GameOverState<TMove>(),
  };

  @override
  IMatchState<TMove> pause() => this;

  @override
  IMatchState<TMove> resume() => this;

  @override
  IMatchState<TMove> afterUndo() => this;
}
