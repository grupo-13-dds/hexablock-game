import '../outcome.dart';
import 'i_match_state.dart';
import 'paused_state.dart';
import 'resolving_state.dart';

/// The match is running and waiting for the next move.
///
/// State pattern: a concrete state. [beginTurn] leads to `ResolvingState`
/// (for a play or a redo) and [pause] to `PausedState`.
final class PlayingState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state.
  const PlayingState();

  @override
  String get name => 'playing';

  @override
  String get refusalReason => 'the match is already running';

  @override
  bool get allowsUndo => true;

  @override
  IMatchState<TMove> start() => this;

  @override
  IMatchState<TMove>? beginTurn() => ResolvingState<TMove>();

  @override
  IMatchState<TMove> endTurn(Outcome outcome) => this;

  @override
  IMatchState<TMove> pause() => PausedState<TMove>();

  @override
  IMatchState<TMove> resume() => this;

  @override
  IMatchState<TMove> afterUndo() => this;
}
