import 'package:domain/engine/states/match_phase.dart';

/// Where a match is, as a screen shows it: what it may offer the player
/// now.
///
/// The screens switch on it instead of the domain's `MatchPhase`, so they
/// name no domain type; [of] maps a phase once, for every game's view model.
enum PhaseView {
  /// The match is not ready for the player: not started, or resolving an
  /// action.
  busy,

  /// The match waits for the player's next action.
  playing,

  /// The match is paused and its clock stopped.
  paused,

  /// The match was won; this is final.
  won,

  /// The match was lost; this is final.
  lost;

  /// How a screen shows a match in [phase].
  static PhaseView of(MatchPhase phase) => switch (phase) {
    MatchPhase.menu || MatchPhase.resolving => PhaseView.busy,
    MatchPhase.playing => PhaseView.playing,
    MatchPhase.paused => PhaseView.paused,
    MatchPhase.victory => PhaseView.won,
    MatchPhase.gameOver => PhaseView.lost,
  };
}
