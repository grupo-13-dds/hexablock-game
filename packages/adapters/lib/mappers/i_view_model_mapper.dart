import 'package:application/use_cases/match_snapshot.dart';

/// Turns one game's match into what its screen draws.
///
/// The per-game part of a match's presentation: `MatchPresenter` runs every
/// game the same way and asks the mapper `main` gives it for the view
/// model, so no code asks which game it shows (AGENTS.md, rule 2). Strategy
/// pattern: the strategy.
///
/// [TState] is the game's state type, read from the [MatchSnapshot];
/// [TViewModel] is what the game's screen draws.
abstract interface class IViewModelMapper<TState, TViewModel> {
  /// The view model of [match]: its state, phase, moves and time, of which
  /// each mapper reads what its screen shows.
  TViewModel toViewModel(MatchSnapshot<TState> match);
}
