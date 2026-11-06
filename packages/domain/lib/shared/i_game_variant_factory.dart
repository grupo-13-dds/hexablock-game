import '../board/i_board_builder.dart';
import '../contracts/i_clonable.dart';
import '../engine/commands/command_history.dart';
import '../engine/commands/move_command.dart';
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

  /// The scoring policy of this variant.
  IScoringPolicy<TState> createScoringPolicy();

  /// The rules of this variant, with any decorators already applied.
  IGameRules<TCell, TMove, TState> createRules();

  /// The state a new match starts from, with randomness seeded by [seed]. A
  /// variant with no randomness ignores [seed].
  TState createInitialState(int seed);

  /// A history for undo, or null when the variant has no undo.
  CommandHistory<MoveCommand<TCell, TMove, TState>>? createHistory();

  /// The progress model of this variant.
  IProgressModel createProgressModel();
}
