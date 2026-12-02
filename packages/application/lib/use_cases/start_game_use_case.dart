import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/engine/events/listener_failed.dart';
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
import '../ports/i_active_match_holder.dart';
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
/// pattern: the moves' events for the animations, the match's events for
/// the sounds, the failures for the log), then holds the session in its
/// `IActiveMatchHolder` and starts it, so the observers hear `MatchStarted`.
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
  /// tells [turnObservers] what each move did, [matchObservers] the match's
  /// events and [failureObservers] each error an observer threw.
  StartGameUseCase(
    this._factory,
    this._clock,
    this._match, {
    required List<IObserver<TEvent>> turnObservers,
    required List<IObserver<IMatchEvent>> matchObservers,
    required List<IObserver<ListenerFailed>> failureObservers,
  }) : _turnObservers = turnObservers,
       _matchObservers = matchObservers,
       _failureObservers = failureObservers;

  final IGameVariantFactory<TCell, TMove, TPiece, TState, TEvent, TSession>
  _factory;
  final IClock _clock;
  final IActiveMatchHolder<TSession> _match;
  final List<IObserver<TEvent>> _turnObservers;
  final List<IObserver<IMatchEvent>> _matchObservers;
  final List<IObserver<ListenerFailed>> _failureObservers;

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
    _connect(session);
    _match.hold(session);
    return session.start();
  }

  /// Subscribes the observers to every channel of [session], before it is
  /// held or started, so none misses an event.
  void _connect(TSession session) {
    for (final observer in _turnObservers) {
      session.subscribeTurns(observer);
    }
    for (final observer in _matchObservers) {
      session.subscribeMatch(observer);
    }
    for (final observer in _failureObservers) {
      session.subscribeFailures(observer);
    }
  }
}
