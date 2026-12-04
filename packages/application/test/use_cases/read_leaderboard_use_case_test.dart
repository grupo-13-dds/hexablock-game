import 'package:application/ports/i_leaderboard_reader.dart';
import 'package:application/ports/leaderboard.dart';
import 'package:application/ports/leaderboard_entry.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/use_cases/leaderboard_request.dart';
import 'package:application/use_cases/read_leaderboard_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:test/test.dart';

/// A leaderboard service that keeps what it was asked and answers one row.
final class _FakeReader implements ILeaderboardReader {
  final List<String> asked = [];

  @override
  Future<RemoteResult<Leaderboard>> read(
    GameId gameId,
    LevelId levelId,
    int limit,
  ) async {
    asked.add('${gameId.value}/${levelId.value}/$limit');
    return RemoteResult.success(
      Leaderboard(
        gameId: gameId,
        levelId: levelId,
        entries: [
          LeaderboardEntry(
            position: 1,
            username: 'ana',
            best: const GameResult(900, false, Duration.zero),
            achievedAt: DateTime.utc(2026, 11, 20, 18),
          ),
        ],
      ),
    );
  }
}

void main() {
  group('ReadLeaderboardUseCase', () {
    test(
      'should_ask_the_overall_top_20_when_the_request_names_only_the_game',
      () async {
        // Rule: API-03.
        // Arrange
        final reader = _FakeReader();
        final read = ReadLeaderboardUseCase(reader);

        // Act
        await read.execute(const LeaderboardRequest(GameId('lines')));

        // Assert
        expect(reader.asked, ['lines//20']);
      },
    );

    test('should_ask_one_level_when_the_request_names_a_level', () async {
      // Rule: API-03.
      // Arrange
      final reader = _FakeReader();
      final read = ReadLeaderboardUseCase(reader);

      // Act
      await read.execute(
        LeaderboardRequest(
          const GameId('fit'),
          levelId: LevelId('fit-01'),
          limit: 5,
        ),
      );

      // Assert
      expect(reader.asked, ['fit/fit-01/5']);
    });

    test('should_give_back_the_rows_when_the_service_answers', () async {
      // Rule: API-03.
      // Arrange
      final read = ReadLeaderboardUseCase(_FakeReader());

      // Act
      final result = await read.execute(
        const LeaderboardRequest(GameId('lines')),
      );

      // Assert
      expect(
        result.fold(
          onSuccess: (board) => board.entries.single.username,
          onFailure: (_) => '',
        ),
        'ana',
      );
    });
  });
}
