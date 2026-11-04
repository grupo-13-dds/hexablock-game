import '../events/move_rejected.dart';
import 'i_match_control.dart';
import 'i_match_state.dart';

/// The rules are running a turn; nothing else can be done meanwhile.
///
/// State pattern: a concrete state. It rejects every action, so a listener that
/// reacts to an event by playing again is refused instead of re-entering the
/// turn.
final class ResolvingState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state acting through [control].
  ResolvingState(this._control);

  final IMatchControl<TMove> _control;

  @override
  String get name => 'resolving';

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
    _control.announce(const MoveRejected('a turn is being resolved'));
    return this;
  }
}
