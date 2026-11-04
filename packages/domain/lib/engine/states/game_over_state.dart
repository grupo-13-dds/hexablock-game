import '../events/move_rejected.dart';
import 'i_match_control.dart';
import 'i_match_state.dart';
import 'playing_state.dart';

/// The match was lost; only an undo can bring it back.
///
/// State pattern: a concrete state. A successful undo returns to
/// [PlayingState].
final class GameOverState<TMove extends Object> implements IMatchState<TMove> {
  /// Creates the state acting through [control].
  GameOverState(this._control);

  final IMatchControl<TMove> _control;

  @override
  String get name => 'game over';

  @override
  IMatchState<TMove> start() => _reject('the match is over');

  @override
  IMatchState<TMove> play(TMove move) => _reject('the match is over');

  @override
  IMatchState<TMove> pause() => _reject('the match is over');

  @override
  IMatchState<TMove> resume() => _reject('the match is over');

  @override
  IMatchState<TMove> undo() => _control.undoMove()
      ? PlayingState<TMove>(_control)
      : _reject('there is nothing to undo');

  @override
  IMatchState<TMove> redo() => _reject('the match is over');

  IMatchState<TMove> _reject(String reason) {
    _control.announce(MoveRejected(reason));
    return this;
  }
}
