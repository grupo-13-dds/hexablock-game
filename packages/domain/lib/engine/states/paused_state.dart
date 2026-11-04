import '../events/match_resumed.dart';
import '../events/move_rejected.dart';
import 'i_match_control.dart';
import 'i_match_state.dart';
import 'playing_state.dart';

/// The match is paused and its clock stopped.
///
/// State pattern: a concrete state. Only [resume] does anything here.
final class PausedState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state acting through [control].
  PausedState(this._control);

  final IMatchControl<TMove> _control;

  @override
  String get name => 'paused';

  @override
  IMatchState<TMove> start() => _reject();

  @override
  IMatchState<TMove> play(TMove move) => _reject();

  @override
  IMatchState<TMove> pause() => _reject();

  @override
  IMatchState<TMove> resume() {
    _control.resumeClock();
    _control.announce(const MatchResumed());
    return PlayingState<TMove>(_control);
  }

  @override
  IMatchState<TMove> undo() => _reject();

  @override
  IMatchState<TMove> redo() => _reject();

  IMatchState<TMove> _reject() {
    _control.announce(const MoveRejected('the match is paused'));
    return this;
  }
}
