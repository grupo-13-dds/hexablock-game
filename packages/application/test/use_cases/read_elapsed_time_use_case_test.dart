import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/read_elapsed_time_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import 'fit_test_level.dart';

/// A clock the test moves forward by hand.
final class _FakeClock implements IClock {
  Duration time = Duration.zero;

  @override
  Duration now() => time;
}

/// The slot of a started Fit match on [clock].
Future<
  FakeActiveMatch<
    UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
  >
>
_startFit(IClock clock) async {
  final match =
      FakeActiveMatch<
        UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
      >();
  await StartGameUseCase(
    FitFactory(testLevel(), const HexGeometry()),
    clock,
    match,
    SessionObservers(
      turns: const <IObserver<IFitEvent>>[],
      match: const [],
      failures: const [],
    ),
  ).execute(const StartGameRequest(seed: 1));
  return match;
}

void main() {
  group('ReadElapsedTimeUseCase', () {
    test('should_give_the_playing_time_when_read', () async {
      // Rule: FIT-11.
      // Arrange: 5 s on the clock.
      final clock = _FakeClock();
      final match = await _startFit(clock);
      clock.time = const Duration(seconds: 5);

      // Act
      final elapsed = await ReadElapsedTimeUseCase(
        match,
      ).execute(const CurrentMatchRequest());

      // Assert
      expect(elapsed, const Duration(seconds: 5));
    });

    test('should_leave_out_the_paused_time_when_read', () async {
      // Rule: FIT-11.
      // Arrange: paused at 5 s, then 7 s more pass while paused.
      final clock = _FakeClock();
      final match = await _startFit(clock);
      clock.time = const Duration(seconds: 5);
      await PauseGameUseCase(match).execute(const CurrentMatchRequest());
      clock.time = const Duration(seconds: 12);

      // Act
      final elapsed = await ReadElapsedTimeUseCase(
        match,
      ).execute(const CurrentMatchRequest());

      // Assert
      expect(elapsed, const Duration(seconds: 5));
    });
  });
}
