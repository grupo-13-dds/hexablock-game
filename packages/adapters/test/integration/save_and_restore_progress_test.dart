import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/state_restored.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/events/match_started.dart';
import 'package:domain/engine/events/match_resumed.dart';
import 'package:domain/engine/events/match_paused.dart';
import 'package:domain/engine/events/i_match_event_visitor.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'package:adapters/mappers/fit_level_json_mapper.dart';
import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:adapters/repositories/in_memory_progress_repository.dart';
import 'package:adapters/repositories/json_level_catalog.dart';
import 'package:application/ports/i_active_match.dart';
import 'package:application/ports/i_logger.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/load_progress_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:application/use_cases/start_level_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/level_stars_progress.dart';
import 'package:domain/variants/fit/fit_level_factory_source.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

/// Drops every message: these tests read the bundled levels, which log
/// nothing.
final class _FakeLogger implements ILogger {
  @override
  void log(String message) {}
}

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// Keeps the result a match announces when it ends, won or lost.
final class _FakeEndCatcher
    implements IObserver<IMatchEvent>, IMatchEventVisitor {
  final List<GameResult> results = [];

  @override
  void onEvent(IMatchEvent event) => event.accept(this);

  @override
  void visitStarted(MatchStarted event) {}

  @override
  void visitPaused(MatchPaused event) {}

  @override
  void visitResumed(MatchResumed event) {}

  @override
  void visitRejected(MoveRejected event) {}

  @override
  void visitRestored(StateRestored event) {}

  @override
  void visitWon(MatchWon event) => results.add(event.result);

  @override
  void visitLost(MatchLost event) => results.add(event.result);
}

/// More moves than any of these matches needs, so a broken match fails the
/// test instead of looping forever.
const int _moveLimit = 2000;

/// The agreed example level (HANDOFF.md, section 3), as the bundled file
/// writes it: ten cells filled by a line of 4, a piece of 5 and one cell.
const String _fitFile = '''
[
  {
    "gameId": "fit", "levelId": "fit-01", "order": 1, "title": "First steps",
    "difficulty": 1, "published": true, "revision": 1,
    "updatedAt": "2026-11-24T00:00:00Z",
    "content": {
      "figure": [[0, 0], [1, 0], [2, 0], [3, 0], [0, 1], [1, 1], [2, 1],
                 [3, 1], [1, 2], [2, 2]],
      "pieces": [[[0, 0], [1, 0], [2, 0], [3, 0]],
                 [[0, 0], [1, 0], [2, 0], [1, 1], [2, 1]],
                 [[0, 0]]],
      "brackets": {"minimumMoves": 3, "secondMoveLimit": 5,
                   "firstTimeLimitSeconds": 30, "secondTimeLimitSeconds": 60}
    }
  }
]
''';

void main() {
  group('Saving and restoring progress through the use cases', () {
    test(
      'should_restore_the_high_score_when_a_lines_game_is_saved_and_loaded',
      () async {
        // Rule: LIN-12.
        // Arrange
        final ends = _FakeEndCatcher();
        const factory = LinesFactory(HexGeometry());
        final repository = InMemoryProgressRepository();
        final match =
            InMemoryActiveMatch<
              GameSession<Color, PlacePiece, LinesState, ILinesEvent>
            >();
        await StartGameUseCase(
          factory,
          _FakeClock(),
          match,
          SessionObservers(
            turns: const <IObserver<ILinesEvent>>[],
            match: [ends],
            failures: const [],
          ),
        ).execute(const StartGameRequest(seed: 3));
        await _playLinesToTheEnd(match);
        final result = ends.results.single;
        await SaveProgressUseCase(
          repository,
          factory.gameId,
          factory.createProgressModel(),
        ).execute(result);

        // Act
        final restored = await LoadProgressUseCase(
          repository,
        ).execute(factory.gameId);

        // Assert
        expect(restored.scoreFor(LevelId.none), result.score);
      },
    );

    test(
      'should_restore_the_high_score_when_a_merge_game_is_saved_and_loaded',
      () async {
        // Rule: MRG-12.
        // Arrange
        final ends = _FakeEndCatcher();
        const factory = MergeFactory(HexGeometry());
        final repository = InMemoryProgressRepository();
        final match =
            InMemoryActiveMatch<
              UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
            >();
        await StartGameUseCase(
          factory,
          _FakeClock(),
          match,
          SessionObservers(
            turns: const <IObserver<IMergeEvent>>[],
            match: [ends],
            failures: const [],
          ),
        ).execute(const StartGameRequest(seed: 3));
        await _playMergeToTheEnd(match);
        final result = ends.results.single;
        await SaveProgressUseCase(
          repository,
          factory.gameId,
          factory.createProgressModel(),
        ).execute(result);

        // Act
        final restored = await LoadProgressUseCase(
          repository,
        ).execute(factory.gameId);

        // Assert
        expect(restored.scoreFor(LevelId.none), result.score);
      },
    );

    test(
      'should_restore_the_stars_when_a_fit_level_is_won_saved_and_loaded',
      () async {
        // Rule: FIT-14, TST-05.
        // Arrange: the level is read from JSON, started by id and solved
        // in its minimum moves with no time, so it earns three stars.
        final ends = _FakeEndCatcher();
        const fit = GameId('fit');
        final level = LevelId('fit-01');
        final repository = InMemoryProgressRepository();
        final catalog = JsonLevelCatalog(
          _fitFile,
          const FitLevelJsonMapper(HexGeometry()),
          _FakeLogger(),
        );
        final match =
            InMemoryActiveMatch<
              UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
            >();
        await StartLevelUseCase(
          catalog,
          const FitLevelFactorySource(HexGeometry()),
          (factory) => StartGameUseCase(
            factory,
            _FakeClock(),
            match,
            SessionObservers(
              turns: const <IObserver<IFitEvent>>[],
              match: [ends],
              failures: const [],
            ),
          ),
        ).execute(level);
        final applyMove =
            ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(match);
        for (final placement in const [
          FitPlacement(0, HexCoord(0, 0)),
          FitPlacement(1, HexCoord(0, 1)),
          FitPlacement(2, HexCoord(3, 1)),
        ]) {
          await applyMove.execute(placement);
        }
        await SaveProgressUseCase(
          repository,
          fit,
          const LevelStarsProgress(),
        ).execute(ends.results.single);

        // Act
        final restored = await LoadProgressUseCase(repository).execute(fit);

        // Assert
        expect(restored.scoreFor(level), 3);
      },
    );
  });
}

/// Plays the first legal placement, again and again, until the match ends.
Future<void> _playLinesToTheEnd(
  IActiveMatch<IGameSession<Color, PlacePiece, LinesState, ILinesEvent>> match,
) async {
  final session = match.current;
  final applyMove =
      ApplyMoveUseCase<Color, PlacePiece, LinesState, ILinesEvent>(match);
  for (
    var played = 0;
    session.phase == MatchPhase.playing && played < _moveLimit;
    played++
  ) {
    final state = session.copyState();
    var accepted = false;
    for (var slot = 0; slot < state.tray.pieces.length && !accepted; slot++) {
      if (state.tray.isUsed(slot)) continue;
      for (final cell in state.board.outline.cells) {
        final result = await applyMove.execute(PlacePiece(slot, cell));
        if (result.accepted) {
          accepted = true;
          break;
        }
      }
    }
    if (!accepted) return;
  }
}

/// Slides in the first direction that changes the board, again and again,
/// until the match ends.
Future<void> _playMergeToTheEnd(
  IActiveMatch<IGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>>
  match,
) async {
  final session = match.current;
  final applyMove =
      ApplyMoveUseCase<MergeTile, SlideMove, MergeState, IMergeEvent>(match);
  for (
    var played = 0;
    session.phase == MatchPhase.playing && played < _moveLimit;
    played++
  ) {
    var accepted = false;
    for (final direction in const HexGeometry().directions) {
      final result = await applyMove.execute(SlideMove(direction));
      if (result.accepted) {
        accepted = true;
        break;
      }
    }
    if (!accepted) return;
  }
}
