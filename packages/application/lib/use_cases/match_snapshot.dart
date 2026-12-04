import 'package:domain/engine/states/match_phase.dart';

/// What a match looks like at one moment: its game state, its phase, the
/// moves played and the playing time. It is the response model
/// `ReadMatchUseCase` gives back, and what `MatchPresenter` hands an
/// `IViewModelMapper` each time the screen must be drawn again.
///
/// Introduce Parameter Object: the mapper's input as one value, so a new
/// thing to show (a counter, a limit) is a new field here and no mapper's
/// signature changes. Each mapper reads only the fields its screen draws:
/// Lines and Merge the state and the phase, Fit also the moves and the time.
/// Immutable.
///
/// [TState] is the game's state type, the same one `IViewModelMapper`
/// already carries: `LinesState`, `MergeState`, `FitState`. Without it the
/// snapshot would hold an `Object` and every mapper would cast it back
/// (AGENTS.md, rule 7). Unbounded, like `IViewModelMapper`'s: the snapshot
/// only carries the state and never calls it.
final class MatchSnapshot<TState> {
  /// Creates the snapshot of a match in [phase] whose game state is [state],
  /// after [moves] moves and [elapsed] of playing time.
  const MatchSnapshot({
    required this.state,
    required this.phase,
    required this.moves,
    required this.elapsed,
  });

  /// A copy of the game's state; the mapper may read it freely.
  final TState state;

  /// Where the match is: playing, paused, won or lost.
  final MatchPhase phase;

  /// The moves played so far, as the match counts them (FIT-10 for Fit).
  final int moves;

  /// The playing time so far, paused time excluded (FIT-11 for Fit).
  final Duration elapsed;

  /// A short line for the log, such as `playing, 12 moves`; the state is
  /// left out, since a board is too long for one line.
  @override
  String toString() => '${phase.name}, $moves moves';
}
