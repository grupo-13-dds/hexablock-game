import 'package:domain/engine/saved_match.dart';
import 'package:domain/shared/optional.dart';

/// Where one game keeps the match the player left unfinished, between
/// plays and across closing the app (LIN-13, MRG-13).
///
/// Port: the application layer declares it, and an adapter implements it
/// (a JSON file on the device), so the use cases never know where or how
/// the match is kept, and the domain never sees a file format. `main` gives
/// each game without levels its own, typed by that game's moves and state.
/// It is kept apart from `IProgressRepository` on purpose: an unfinished
/// match never touches the high score (LIN-12, MRG-12).
abstract interface class ISavedMatchRepository<TMove, TState> {
  /// The match kept for this game, or nothing. A missing, empty or
  /// unreadable save, or one in another format version, reads as nothing,
  /// so the game simply starts a new match.
  Future<Optional<SavedMatch<TMove, TState>>> load();

  /// Keeps [savedMatch] as this game's match, replacing what was kept.
  Future<void> save(SavedMatch<TMove, TState> savedMatch);

  /// Forgets this game's match, so the next opening starts a new one.
  Future<void> clear();
}
