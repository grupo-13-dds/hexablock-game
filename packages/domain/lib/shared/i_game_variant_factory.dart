import '../board/i_board_builder.dart';
import '../capabilities/i_move_counted.dart';
import '../capabilities/i_timed.dart';
import '../contracts/i_random_source.dart';
import '../contracts/i_clonable.dart';
import '../engine/commands/i_command_history.dart';
import '../engine/i_game_rules.dart';
import '../engine/i_game_state.dart';
import 'game_id.dart';
import 'i_piece_source.dart';
import 'i_progress_model.dart';
import 'i_scoring_policy.dart';

/// Makes the family of objects that one game variant is made of.
///
/// Abstract Factory pattern: the abstract factory. It only produces the objects
/// of a variant; board creation, pieces and points live in those objects. Each variant has one
/// concrete factory, created once in `main`; its configuration or level data
/// goes to the factory constructor. The engine and the use cases only
/// see this interface.
abstract interface class IGameVariantFactory<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The identifier of the variant.
  GameId get gameId;

  /// The builder of this variant's board, already set up with its size.
  IBoardBuilder<TCell> createBoardBuilder();

  /// The source of the pieces of this variant.
  IPieceSource<TPiece> createPieceSource();

  /// The scoring policy of this variant, already wrapped in its own scoring
  /// decorators. The policy reads the moves made from [moves] and the playing
  /// time from [time], both read-only; a variant that needs neither ignores
  /// them. One signature for every variant is the trade-off: the engine
  /// builds every variant the same way.
  IScoringPolicy<TState> createScoringPolicy(IMoveCounted moves, ITimed time);

  /// The rules of this variant, scoring every turn with [scoring] (the policy
  /// [createScoringPolicy] made). [moves], [time] and [random] are the
  /// engine's counter, timer and single random generator; a variant that
  /// needs none of them ignores them, the same trade-off as above. Rules that
  /// draw keep [random] and draw from it: the engine restores it in place on
  /// undo and redo, so the same draws come back. No variant's rules read
  /// [moves] or [time] today; they stay so that rules with a move limit or a
  /// time limit can be written without changing this interface.
  IGameRules<TCell, TMove, TState> createRules(
    IScoringPolicy<TState> scoring,
    IMoveCounted moves,
    ITimed time,
    IRandomSource random,
  );

  /// The state a new match starts from, drawing what it needs from [random],
  /// the engine's generator (the same one [createRules] receives). A variant
  /// with no randomness draws nothing.
  TState createInitialState(IRandomSource random);

  /// A new history for undo and redo, never null: a variant without undo
  /// returns a `NoHistory`, the Null Object, so whoever assembles a match
  /// passes it on without checking which variant it is.
  ICommandHistory createHistory();

  /// The progress model of this variant.
  IProgressModel createProgressModel();
}
