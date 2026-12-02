import '../board/board.dart';
import '../board/i_board_builder.dart';
import '../capabilities/i_move_counted.dart';
import '../capabilities/i_timed.dart';
import '../contracts/i_clonable.dart';
import '../engine/i_game_engine.dart';
import '../engine/i_game_rules.dart';
import '../engine/i_game_session.dart';
import '../engine/i_game_state.dart';
import '../engine/i_match_timer.dart';
import '../engine/i_move_counter.dart';
import '../engine/states/i_match_state.dart';
import 'game_id.dart';
import 'i_piece_source.dart';
import 'i_progress_model.dart';
import 'i_scoring_policy.dart';
import '../engine/events/i_domain_event.dart';

/// Makes the family of objects that one game variant is made of.
///
/// Abstract Factory pattern: the abstract factory. It only produces the objects
/// of a variant; board creation, pieces and points live in those objects. Each variant has one
/// concrete factory, created once in `main`; its configuration or level data
/// goes to the factory constructor. A use case that needs a variant's parts
/// reaches them through this interface and never names a concrete factory.
///
/// [TSession] is the session the variant's matches run in, one of the
/// family's products: each factory binds its own, `GameSession` for a
/// variant without undo (Lines) and `UndoableGameSession` for one with undo
/// (Fit, Merge). Code generic over the factory therefore hands each match's
/// consumer exactly the session type the variant has, so a Lines match has
/// no undo request to call, by type.
abstract interface class IGameVariantFactory<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent,
  TSession extends IGameSession<TCell, TMove, TState, TEvent>
> {
  /// The identifier of the variant.
  GameId get gameId;

  /// The builder of this variant's board, already set up with its size.
  ///
  /// The code that starts a match builds the board with it and hands the
  /// board to [createInitialState]: the client combines the products, as the
  /// Abstract Factory pattern intends (§3.3 lists the board shape among
  /// them).
  IBoardBuilder<TCell> createBoardBuilder();

  /// The source of the pieces of this variant.
  ///
  /// Like [createBoardBuilder], the code that starts a match takes it and
  /// hands it to [createInitialState]; the state keeps the source it is
  /// dealt from. §3.3 lists the piece source among the products.
  IPieceSource<TPiece> createPieceSource();

  /// The scoring policy of this variant, already wrapped in its own scoring
  /// decorators. The policy reads the moves made from [moves] and the playing
  /// time from [time], both read-only; a variant that needs neither ignores
  /// them. One signature for every variant is the trade-off: every variant
  /// is assembled the same way.
  IScoringPolicy<TState> createScoringPolicy(IMoveCounted moves, ITimed time);

  /// The rules of this variant, scoring every turn with [scoring] (the policy
  /// [createScoringPolicy] made). [moves] and [time] are the match's move
  /// count and playing time, both read-only; a variant that needs neither
  /// ignores them, the same trade-off as above. No variant's rules read them
  /// today; they stay so that rules with a move limit or a time limit can be
  /// written without changing this interface. Rules receive no generator:
  /// they draw from the one in the state they are handed each turn.
  IGameRules<TCell, TMove, TState, TEvent> createRules(
    IScoringPolicy<TState> scoring,
    IMoveCounted moves,
    ITimed time,
  );

  /// The state a new match starts from, on [board] (built with
  /// [createBoardBuilder]) and dealt from [pieces] (from
  /// [createPieceSource]); the caller makes both, and this method combines
  /// them the variant's own way (its tray size, its starting tiles, its
  /// checks). It also makes the match's only generator from [seed], since
  /// only the variant knows whether it is random: a random variant (Lines,
  /// Merge) seeds a `SeededRandom` with it, and a variant with no randomness
  /// (Fit) ignores [seed] and gives its state a `NoRandom` (Null Object), so
  /// the caller never needs to know which variants are random. The state
  /// deals its opening with that generator and keeps it with [pieces]:
  /// every later draw comes from the state, so a copy of the state is also
  /// a copy of what comes next. The seed is data from outside the domain;
  /// the domain never draws one itself.
  TState createInitialState(
    Board<TCell> board,
    IPieceSource<TPiece> pieces,
    int seed,
  );

  /// The session of one new match, played on [engine] and starting in the
  /// match state [initial] (normally `MenuState`; the caller passes it, so
  /// no factory names a concrete state). [moveCounter] and [timer] are the
  /// match's count and clock, the same objects the caller passed to
  /// [createScoringPolicy] and [createRules]. A variant with undo also gives its session a
  /// new history of its own depth; one without undo gives it none.
  TSession createSession(
    IGameEngine<TCell, TMove, TState, TEvent> engine,
    IMatchState<TCell, TMove, TState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
  });

  /// The progress model of this variant.
  IProgressModel createProgressModel();
}
