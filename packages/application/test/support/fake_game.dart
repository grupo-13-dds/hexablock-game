import 'package:application/application.dart';
import 'package:domain/board/i_board_builder.dart';
import 'package:domain/board/standard_board_builder.dart';
import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/board/hex_board.dart';
import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/engine/turn_template.dart';
import 'package:domain/engine/validation.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/game_result.dart';
import 'package:domain/shared/i_game_variant_factory.dart';
import 'package:domain/shared/i_piece_source.dart';
import 'package:domain/shared/i_progress_model.dart';
import 'package:domain/shared/i_scoring_policy.dart';
import 'package:domain/shared/progress.dart';

/// A neutral fake game for the use case tests: a counter that wins at 10 and
/// loses at -5, a move adds its value and scores its absolute value. It
/// belongs to no variant, so the tests prove the use cases depend on none.
final class FakeCell implements IClonable<FakeCell> {
  const FakeCell();

  @override
  FakeCell clone() => const FakeCell();
}

final class FakeState implements IGameState<FakeCell, FakeState> {
  FakeState({this.counter = 0, this.score = 0, HexBoard<FakeCell>? board})
    : board = board ?? StandardBoardBuilder<FakeCell>(radius: 1).build();

  int counter;

  /// The seed the factory built this state with.
  int seed = 0;

  @override
  int score;

  @override
  final HexBoard<FakeCell> board;

  @override
  FakeState clone() =>
      FakeState(counter: counter, score: score, board: board.clone())
        ..seed = seed;
}

final class FakeRules extends TurnTemplate<FakeCell, int, FakeState> {
  @override
  Validation validate(FakeState state, int move) => move == 0
      ? const Validation.rejected('zero is not a move')
      : const Validation.accepted();

  @override
  void apply(FakeState state, int move, List<IDomainEvent> events) {
    state.counter += move;
  }

  @override
  void resolve(FakeState state, List<IDomainEvent> events) {}

  @override
  int score(FakeState before, FakeState after, List<IDomainEvent> events) =>
      (after.counter - before.counter).abs();

  @override
  Outcome evaluate(FakeState state) {
    if (state.counter >= 10) return Outcome.won;
    if (state.counter <= -5) return Outcome.lost;
    return Outcome.playing;
  }
}

/// Records every result it receives and keeps the best score.
final class FakeProgressModel implements IProgressModel {
  final List<GameResult> results = [];

  @override
  Progress record(Progress saved, GameResult result) {
    results.add(result);
    return result.score > saved.highScore
        ? saved.withHighScore(result.score)
        : saved;
  }
}

final class _FakePieceSource implements IPieceSource<int> {
  const _FakePieceSource();

  @override
  int next(IRandomSource random) => 1;
}

final class _FakeScoring implements IScoringPolicy<FakeState> {
  const _FakeScoring();

  @override
  int pointsFor(FakeState before, FakeState after, List<IDomainEvent> events) =>
      0;
}

/// The fake game's factory; with [withUndo] it gives the engine a history.
final class FakeFactory
    implements IGameVariantFactory<FakeCell, int, int, FakeState> {
  FakeFactory({this.withUndo = true});

  final bool withUndo;
  final FakeProgressModel progressModel = FakeProgressModel();

  @override
  GameId get gameId => const GameId('fake');

  @override
  IBoardBuilder<FakeCell> createBoardBuilder() =>
      StandardBoardBuilder<FakeCell>(radius: 1);

  @override
  IPieceSource<int> createPieceSource() => const _FakePieceSource();

  @override
  IScoringPolicy<FakeState> createScoringPolicy() => const _FakeScoring();

  @override
  IGameRules<FakeCell, int, FakeState> createRules() => FakeRules();

  @override
  FakeState createInitialState(int seed) => FakeState()..seed = seed;

  @override
  CommandHistory<MoveCommand<FakeCell, int, FakeState>>? createHistory() =>
      withUndo ? CommandHistory() : null;

  @override
  IProgressModel createProgressModel() => progressModel;
}

/// Hands out [factory] and records what each play asked for.
final class FakeProvider
    implements IVariantFactoryProvider<FakeCell, int, int, FakeState> {
  FakeProvider(this.factory);

  final FakeFactory factory;
  final List<String?> levelIds = [];
  final List<ITimed> timers = [];

  @override
  Future<IGameVariantFactory<FakeCell, int, int, FakeState>> forPlay(
    String? levelId,
    ITimed timer,
  ) async {
    levelIds.add(levelId);
    timers.add(timer);
    return factory;
  }
}

/// A clock the test moves by hand.
final class FakeClock implements IClock {
  Duration time = Duration.zero;

  @override
  Duration now() => time;
}

/// Returns the same number every time.
final class FakeFixedRandom implements IRandomSource {
  const FakeFixedRandom(this.value);

  final int value;

  @override
  int nextInt(int max) => value;
}

/// An in-memory progress repository (TST-05).
final class FakeProgressRepository implements IProgressRepository {
  final Map<GameId, Progress> saved = {};
  int saves = 0;

  @override
  Future<Progress> load(GameId gameId) async => saved[gameId] ?? Progress();

  @override
  Future<void> save(GameId gameId, Progress progress) async {
    saves++;
    saved[gameId] = progress;
  }
}

/// Collects every event in order.
final class FakeRecordingListener implements IDomainEventListener {
  final List<String> names = [];

  @override
  void onEvent(IDomainEvent event) => names.add(event.name);
}

/// Starts a match of the fake game with [factory] and a clock at zero.
Future<GameSession<FakeCell, int, FakeState>> startFakeGame({
  FakeFactory? factory,
  FakeClock? clock,
}) => StartGameUseCase<FakeCell, int, int, FakeState>(
  providers: FakeProvider(factory ?? FakeFactory()),
  clock: clock ?? FakeClock(),
  seeds: const FakeFixedRandom(7),
).execute(const StartGameRequest());

/// Plays [moves] in [session], in order.
Future<void> playAll(
  GameSession<FakeCell, int, FakeState> session,
  List<int> moves,
) async {
  const apply = ApplyMoveUseCase<FakeCell, int, FakeState>();
  for (final move in moves) {
    await apply.execute(ApplyMoveRequest(session, move));
  }
}
