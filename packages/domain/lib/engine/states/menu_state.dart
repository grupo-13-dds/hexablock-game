import '../events/match_started.dart';
import '../events/move_rejected.dart';
import 'i_match_control.dart';
import 'i_match_state.dart';
import 'playing_state.dart';

/// The match is set up but has not started.
///
/// State pattern: a concrete state. Only [start] does anything here.
final class MenuState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state acting through [control].
  MenuState(this._control);

  final IMatchControl<TMove> _control;

  @override
  String get name => 'menu';

  @override
  IMatchState<TMove> start() {
    _control.startClock();
    _control.announce(const MatchStarted());
    return PlayingState<TMove>(_control);
  }

  @override
  IMatchState<TMove> play(TMove move) => _reject();

  @override
  IMatchState<TMove> pause() => _reject();

  @override
  IMatchState<TMove> resume() => _reject();

  @override
  IMatchState<TMove> undo() => _reject();

  @override
  IMatchState<TMove> redo() => _reject();

  IMatchState<TMove> _reject() {
    _control.announce(const MoveRejected('the match has not started'));
    return this;
  }
}
