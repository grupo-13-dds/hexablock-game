import 'package:adapters/repositories/in_memory_progress_repository.dart';
import 'package:application/use_cases/apply_move_request.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/load_progress_use_case.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/events/match_lost.dart';
import 'package:domain/engine/events/match_won.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// Keeps the result a match announces when it ends, won or lost.
final class _FakeEndCatcher implements IDomainEventListener {
  final List<GameResult> results = [];

  @override
  void onEvent(IDomainEvent event) {
    if (event is MatchWon) results.add(event.result);
    if (event is MatchLost) results.add(event.result);
  }
}

/// More moves than any of these matches needs, so a broken match fails the
/// test instead of looping forever.
const int _moveLimit = 2000;

void main() {
  group('Saving and restoring progress through the use cases', () {
    test(
      'should_restore_the_high_score_when_a_lines_game_is_saved_and_loaded',
      () async {
        // Rule: LIN-12.
        // Arrange
        const factory = LinesFactory(HexGeometry());
        final repository = InMemoryProgressRepository();
        final session = await StartGameUseCase(
          factory,
          _FakeClock(),
        ).execute(const StartGameRequest(seed: 3));
        final ends = _FakeEndCatcher();
        session.subscribe(ends);
        await _playLinesToTheEnd(session);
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
        const factory = MergeFactory(HexGeometry());
        final repository = InMemoryProgressRepository();
        final session = await StartGameUseCase(
          factory,
          _FakeClock(),
        ).execute(const StartGameRequest(seed: 3));
        final ends = _FakeEndCatcher();
        session.subscribe(ends);
        await _playMergeToTheEnd(session);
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
  });
}

/// Plays the first legal placement, again and again, until the match ends.
Future<void> _playLinesToTheEnd(
  IGameSession<Color, PlacePiece, LinesState> session,
) async {
  final applyMove = ApplyMoveUseCase<Color, PlacePiece, LinesState>();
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
        final result = await applyMove.execute(
          ApplyMoveRequest(session, PlacePiece(slot, cell)),
        );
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
  IGameSession<MergeTile, SlideMove, MergeState> session,
) async {
  final applyMove = ApplyMoveUseCase<MergeTile, SlideMove, MergeState>();
  for (
    var played = 0;
    session.phase == MatchPhase.playing && played < _moveLimit;
    played++
  ) {
    var accepted = false;
    for (final direction in const HexGeometry().directions) {
      final result = await applyMove.execute(
        ApplyMoveRequest(session, SlideMove(direction)),
      );
      if (result.accepted) {
        accepted = true;
        break;
      }
    }
    if (!accepted) return;
  }
}
