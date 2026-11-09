import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/outcome.dart';

import 'game_session.dart';

/// How a match stands after a request: everything a screen needs to repaint.
///
/// A snapshot: animations and sounds come from the domain events the session
/// publishes, not from here (UC-6).
final class MoveResponse<TState> {
  /// Creates the response.
  const MoveResponse({
    required this.accepted,
    required this.state,
    required this.score,
    required this.phase,
    required this.outcome,
    required this.canUndo,
    required this.canRedo,
    required this.elapsed,
  });

  /// Whether the request took effect.
  final bool accepted;

  /// The state of the game after the request, as a copy.
  final TState state;

  /// The points earned so far.
  final int score;

  /// The name of the match's phase after the request.
  final String phase;

  /// Whether the match goes on, is won or is lost.
  final Outcome outcome;

  /// Whether an undo would be accepted now.
  final bool canUndo;

  /// Whether a redo would be accepted now.
  final bool canRedo;

  /// The playing time so far.
  final Duration elapsed;

  @override
  String toString() =>
      'MoveResponse(accepted: $accepted, phase: $phase, '
      'outcome: ${outcome.name}, score: $score)';
}

/// Takes a snapshot of [session]; [accepted] tells whether the request took
/// effect. Package-internal: `application.dart` does not export it.
MoveResponse<TState> snapshotOf<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>(GameSession<TCell, TMove, TState> session, {required bool accepted}) =>
    MoveResponse<TState>(
      accepted: accepted,
      state: session.state,
      score: session.score,
      phase: session.phase,
      outcome: session.outcome,
      canUndo: session.canUndo,
      canRedo: session.canRedo,
      elapsed: session.elapsed,
    );
