import 'package:domain/engine/states/match_phase.dart';

/// Turns one game's state into what its screen draws.
///
/// The per-game part of a match's presentation: `MatchPresenter` runs every
/// game the same way and asks the mapper `main` gives it for the view
/// model, so no code asks which game it shows (AGENTS.md, rule 2). Strategy
/// pattern: the strategy.
abstract interface class IViewModelMapper<TState, TViewModel> {
  /// The view model of a match in [phase] whose game state is [state].
  TViewModel toViewModel(TState state, MatchPhase phase);
}
