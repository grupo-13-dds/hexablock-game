import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/i_progress_model.dart';

/// One match in progress, as the outer layers see it.
///
/// `StartGameUseCase` returns it; the view model keeps it and hands it back
/// in every request. Facade pattern: it gives the outer layers a small,
/// read-only view of the engine, the rules and the timer of the match. It
/// exposes no way to play, undo or pause, so every action goes through a use
/// case and through any aspect that wraps it (UC-3).
final class GameSession<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  GameSession._(this._parts);

  final SessionParts<TCell, TMove, TState> _parts;

  /// The game being played.
  GameId get gameId => _parts.gameId;

  /// The level being played, or null for variants without levels.
  String? get levelId => _parts.levelId;

  /// The current state of the game, as a copy.
  TState get state => _parts.engine.state;

  /// The name of the current phase of the match, such as `playing`.
  String get phase => _parts.engine.matchState.name;

  /// Whether the match goes on, is won or is lost.
  Outcome get outcome => _parts.rules.evaluate(_parts.engine.state);

  /// The playing time so far, without the time spent paused.
  Duration get elapsed => _parts.timer.elapsed;

  /// The points earned so far.
  int get score => _parts.engine.state.score;

  /// Whether an undo would be accepted now; false for games without undo.
  bool get canUndo => _parts.engine.undoable?.canUndo ?? false;

  /// Whether a redo would be accepted now; false for games without undo.
  bool get canRedo => _parts.engine.undoable?.canRedo ?? false;

  /// Starts sending the match's domain events to [listener] (Observer).
  void subscribe(IDomainEventListener listener) =>
      _parts.engine.subscribe(listener);

  /// Stops sending the match's domain events to [listener].
  void unsubscribe(IDomainEventListener listener) =>
      _parts.engine.unsubscribe(listener);
}

/// The parts behind a [GameSession]. Only the use cases of this package see
/// them: `application.dart` does not export this type.
final class SessionParts<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// Groups the parts of one match.
  const SessionParts({
    required this.gameId,
    required this.levelId,
    required this.engine,
    required this.rules,
    required this.timer,
    required this.progressModel,
  });

  /// The game being played.
  final GameId gameId;

  /// The level being played, if any.
  final String? levelId;

  /// The engine that runs the match.
  final GameEngine<TCell, TMove, TState> engine;

  /// The rules the engine plays with, used to tell how the match stands.
  final IGameRules<TCell, TMove, TState> rules;

  /// The playing time of the match.
  final MatchTimer timer;

  /// How a finished play of this game changes its saved progress.
  final IProgressModel progressModel;
}

/// Opens a session over [parts]. Package-internal, like [SessionParts].
GameSession<TCell, TMove, TState> openSession<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>(SessionParts<TCell, TMove, TState> parts) => GameSession._(parts);

/// The parts behind [session]. Package-internal, like [SessionParts].
SessionParts<TCell, TMove, TState> partsOf<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>(GameSession<TCell, TMove, TState> session) => session._parts;
