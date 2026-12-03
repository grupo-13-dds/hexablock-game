import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/shared/i_game_variant_factory.dart';

import '../i_use_case.dart';
import '../ports/i_active_match_setter.dart';
import 'session_observers.dart';
import 'start_game_request.dart';

/// Starts a match of one variant, keeps it as the active match, and gives
/// back whether the match accepted the start.
///
/// One generic class for every variant (ARC-03): `main` creates one per
/// variant with that variant's factory, and nothing here names a game. It
/// only assembles the match from the factory's products, in this order: a
/// new move counter and a new timer for the match, the scoring policy and
/// the rules reading them, the board and the pieces, which the factory
/// combines into the start state with the match's generator, the engine on
/// that state, and the session the factory chooses. It subscribes the
/// observers `main` gives it to the session's three channels (Observer
/// pattern: a move's events, the match's events, the observers' failures),
/// then puts the session in its
/// `IActiveMatchSetter` (`replace`) and starts it, so the observers hear `MatchStarted`.
///
/// It never hands the session out: the use cases of the active match find
/// it through their `IActiveMatch` port, so no driving adapter holds a
/// domain session (AGENTS.md, rule 9). [TSession] is the factory's own
/// session class and the type of the slot `main` gives it: an
/// `UndoableGameSession` for Merge and Fit, whose slots the undo use cases
/// accept, and a `GameSession` for Lines, whose slot they do not (§3.2).
final class StartGameUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent,
  TSession extends IGameSession<TCell, TMove, TState, TEvent>
>
    implements IUseCase<StartGameRequest, ActionResult> {
  /// Creates the use case for the variant [_factory] makes, timing every
  /// match with [_clock] and keeping it in [_match]. Every match it starts
  /// is connected to [_observers].
  StartGameUseCase(this._factory, this._clock, this._match, this._observers);

  final IGameVariantFactory<TCell, TMove, TPiece, TState, TEvent, TSession>
  _factory;
  final IClock _clock;
  final IActiveMatchSetter<TSession> _match;
  final SessionObservers<TEvent> _observers;

  @override
  Future<ActionResult> execute(StartGameRequest input) async {
    final counter = MoveCounter();
    final timer = MatchTimer(_clock);
    final scoring = _factory.createScoringPolicy(counter, timer);
    final rules = _factory.createRules(scoring, counter, timer);
    final state = _factory.createInitialState(
      _factory.createBoardBuilder().build(),
      _factory.createPieceSource(),
      input.seed,
    );
    final session = _factory.createSession(
      GameEngine<TCell, TMove, TState, TEvent>(rules, state),
      MenuState<TCell, TMove, TState>(),
      moveCounter: counter,
      timer: timer,
    );
    _observers.connect(session);
    _match.replace(session);
    return session.start();
  }
}
