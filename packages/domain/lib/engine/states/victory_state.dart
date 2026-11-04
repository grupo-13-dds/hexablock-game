import '../events/move_rejected.dart';
import 'i_match_control.dart';
import 'i_match_state.dart';

/// The match was won; nothing more can be done.
///
/// State pattern: a concrete state that rejects every action.
final class VictoryState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state acting through [control].
  VictoryState(this._control);

  final IMatchControl<TMove> _control;

  @override
  String get name => 'victory';

  @override
  IMatchState<TMove> start() => _reject();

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
    _control.announce(const MoveRejected('the match is over'));
    return this;
  }
}
