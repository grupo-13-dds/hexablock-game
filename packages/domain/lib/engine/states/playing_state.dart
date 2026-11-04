import '../events/match_paused.dart';
import '../events/move_rejected.dart';
import '../outcome.dart';
import 'game_over_state.dart';
import 'i_match_control.dart';
import 'i_match_state.dart';
import 'paused_state.dart';
import 'resolving_state.dart';
import 'victory_state.dart';

/// The match is running and waiting for the next move.
///
/// State pattern: a concrete state. Playing a move passes through
/// [ResolvingState] while the rules run, then lands in the state the outcome
/// calls for.
final class PlayingState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state acting through [control].
  PlayingState(this._control);

  final IMatchControl<TMove> _control;

  @override
  String get name => 'playing';

  @override
  IMatchState<TMove> start() => _reject('the match has already started');

  @override
  IMatchState<TMove> play(TMove move) {
    _control.transition(ResolvingState<TMove>(_control));
    try {
      return switch (_control.playMove(move)) {
        Outcome.playing => this,
        Outcome.won => VictoryState<TMove>(_control),
        Outcome.lost => GameOverState<TMove>(_control),
      };
    } catch (_) {
      _control.transition(this);
      rethrow;
    }
  }

  @override
  IMatchState<TMove> pause() {
    _control.pauseClock();
    _control.announce(const MatchPaused());
    return PausedState<TMove>(_control);
  }

  @override
  IMatchState<TMove> resume() => _reject('the match is not paused');

  @override
  IMatchState<TMove> undo() =>
      _control.undoMove() ? this : _reject('there is nothing to undo');

  @override
  IMatchState<TMove> redo() {
    final outcome = _control.redoMove();
    if (outcome == null) return _reject('there is nothing to redo');
    return switch (outcome) {
      Outcome.playing => this,
      Outcome.won => VictoryState<TMove>(_control),
      Outcome.lost => GameOverState<TMove>(_control),
    };
  }

  IMatchState<TMove> _reject(String reason) {
    _control.announce(MoveRejected(reason));
    return this;
  }
}
