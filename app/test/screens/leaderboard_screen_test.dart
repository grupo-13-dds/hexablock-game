import 'dart:async';

import 'package:adapters/presenters/leaderboard/high_score_result_label.dart';
import 'package:adapters/presenters/leaderboard/leaderboard_presenter.dart';
import 'package:adapters/presenters/leaderboard/level_stars_result_label.dart';
import 'package:adapters/presenters/leaderboard/ranked_game.dart';
import 'package:application/i_use_case.dart';
import 'package:application/ports/leaderboard.dart';
import 'package:application/ports/leaderboard_entry.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/use_cases/current_session.dart';
import 'package:application/use_cases/leaderboard_request.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/optional.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/l10n/localized_texts.dart';
import 'package:hexablock/screens/leaderboard_screen.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/leaderboard_button.dart';

/// A leaderboard reader that answers what [_answer] gives for each request,
/// and keeps the requests.
final class _FakeRead
    implements IUseCase<LeaderboardRequest, RemoteResult<Leaderboard>> {
  _FakeRead(this._answer);

  final RemoteResult<Leaderboard> Function(LeaderboardRequest request) _answer;
  final List<LeaderboardRequest> requests = [];

  @override
  Future<RemoteResult<Leaderboard>> execute(LeaderboardRequest input) async {
    requests.add(input);
    return _answer(input);
  }
}

/// A session that names [_player].
final class _FakeSession implements IUseCase<CurrentSession, Optional<String>> {
  const _FakeSession(this._player);

  final Optional<String> _player;

  @override
  Future<Optional<String>> execute(CurrentSession input) async => _player;
}

/// Ana first and Ben second on [request]'s board, both with [best].
RemoteResult<Leaderboard> _anaAndBen(
  LeaderboardRequest request,
  GameResult best,
) => RemoteResult.success(
  Leaderboard(
    gameId: request.gameId,
    levelId: request.levelId,
    entries: [
      for (final name in ['ana', 'ben'])
        LeaderboardEntry(
          position: name == 'ana' ? 1 : 2,
          username: name,
          best: best,
          achievedAt: DateTime.utc(2026, 11, 20),
        ),
    ],
  ),
);

/// The look with its effects off, so the floor stands still and
/// `pumpAndSettle` ends.
final GameTheme _still = GameTheme.neonArcade.withEffects(ValueNotifier(false));

/// The screen of [games], not pumped yet.
Widget _screen(
  List<RankedGame> games, {
  Optional<String> player = const Optional.none(),
}) => MaterialApp(
  home: LeaderboardScreen(
    look: _still,
    presenterFor: (view) => LeaderboardPresenter(
      games: games,
      readSession: _FakeSession(player),
      texts: LocalizedTexts(ValueNotifier(const Locale('en'))),
      view: view,
    ),
  ),
);

Future<void> _openScreen(
  WidgetTester tester,
  List<RankedGame> games, {
  Optional<String> player = const Optional.none(),
}) async {
  await tester.pumpWidget(_screen(games, player: player));
  await tester.pumpAndSettle();
}

/// [text] inside the widget keyed [key].
Finder _inside(String key, String text) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.text(text));

RankedGame _lines() => RankedGame(
  title: 'Hexa Lines',
  gameId: const GameId('lines'),
  read: _FakeRead(
    (request) =>
        _anaAndBen(request, const GameResult(900, false, Duration.zero)),
  ),
  label: const HighScoreResultLabel(),
);

RankedGame _fit(_FakeRead read) => RankedGame(
  title: 'Hexa Fit',
  gameId: const GameId('fit'),
  read: read,
  label: const LevelStarsResultLabel(),
  levels: () async => [LevelId('fit-1'), LevelId('fit-2')],
);

/// A leaderboard reader that answers only when [_answer] completes.
final class _FakeWaitingRead
    implements IUseCase<LeaderboardRequest, RemoteResult<Leaderboard>> {
  _FakeWaitingRead(this._answer);

  final Completer<RemoteResult<Leaderboard>> _answer;

  @override
  Future<RemoteResult<Leaderboard>> execute(LeaderboardRequest input) =>
      _answer.future;
}

/// Lines, whose ranking arrives only when [answer] does.
RankedGame _waiting(Completer<RemoteResult<Leaderboard>> answer) => RankedGame(
  title: 'Hexa Lines',
  gameId: const GameId('lines'),
  read: _FakeWaitingRead(answer),
  label: const HighScoreResultLabel(),
);

void main() {
  group('LeaderboardScreen', () {
    testWidgets('should_show_each_row_when_it_opens', (tester) async {
      // Rule: API-03.
      // Arrange
      // Act
      await _openScreen(tester, [_lines()]);

      // Assert
      expect(_inside('row-1', 'ana'), findsOneWidget);
      expect(find.text('900 points'), findsNWidgets(2));
    });

    testWidgets('should_highlight_the_player_when_they_are_signed_in', (
      tester,
    ) async {
      // Rule: API-03.
      // Arrange
      // Act
      await _openScreen(tester, [_lines()], player: const Optional.of('ben'));

      // Assert
      expect(_inside('row-2', 'ben (you)'), findsOneWidget);
      expect(_inside('player-row', 'ben'), findsOneWidget);
    });

    testWidgets('should_show_the_levels_when_a_level_based_game_is_picked', (
      tester,
    ) async {
      // Rule: API-03.
      // Arrange
      final read = _FakeRead(
        (request) => _anaAndBen(
          request,
          const GameResult(3, true, Duration(seconds: 40)),
        ),
      );
      await _openScreen(tester, [_lines(), _fit(read)]);

      // Act
      await tester.tap(find.byKey(const Key('game-1')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.text('3 stars, 0:40'), findsNWidgets(2));
      expect(read.requests.single.levelId, LevelId('fit-1'));
    });

    testWidgets('should_read_that_level_when_a_level_is_picked', (
      tester,
    ) async {
      // Rule: API-03.
      // Arrange
      final read = _FakeRead(
        (request) => _anaAndBen(
          request,
          const GameResult(3, true, Duration(seconds: 40)),
        ),
      );
      await _openScreen(tester, [_fit(read)]);

      // Act
      await tester.tap(find.byKey(const Key('board')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Level 2').last);
      await tester.pumpAndSettle();

      // Assert
      expect(read.requests.last.levelId, LevelId('fit-2'));
    });

    testWidgets('should_show_the_message_when_the_server_is_unreachable', (
      tester,
    ) async {
      // Rule: API-03.
      // Arrange
      final offline = RankedGame(
        title: 'Hexa Lines',
        gameId: const GameId('lines'),
        read: _FakeRead(
          (_) => RemoteResult.failure(
            const RemoteFailure(
              RemoteFailureKind.offline,
              code: 'NETWORK_UNREACHABLE',
              message: 'no connection',
            ),
          ),
        ),
        label: const HighScoreResultLabel(),
      );

      // Act
      await _openScreen(tester, [offline]);

      // Assert
      expect(
        find.text(
          'Cannot reach the server. Check the connection and try again.',
        ),
        findsOneWidget,
      );
    });
    testWidgets('should_show_the_skeleton_when_the_ranking_is_being_read', (
      tester,
    ) async {
      // Rule: API-03.
      // Arrange
      final answer = Completer<RemoteResult<Leaderboard>>();

      // Act
      await tester.pumpWidget(_screen([_waiting(answer)]));
      await tester.pump();

      // Assert
      expect(
        [
          find.byKey(const Key('skeleton')).evaluate().length,
          find.byKey(const Key('row-1')).evaluate().length,
        ],
        [1, 0],
      );
    });

    testWidgets(
      'should_replace_the_skeleton_with_the_rows_when_the_ranking_arrives',
      (tester) async {
        // Rule: API-03.
        // Arrange
        final answer = Completer<RemoteResult<Leaderboard>>();
        await tester.pumpWidget(_screen([_waiting(answer)]));
        await tester.pump();

        // Act
        answer.complete(
          _anaAndBen(
            LeaderboardRequest(const GameId('lines')),
            const GameResult(900, false, Duration.zero),
          ),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(
          [
            find.byKey(const Key('skeleton')).evaluate().length,
            _inside('row-1', 'ana').evaluate().length,
          ],
          [0, 1],
        );
      },
    );

    testWidgets('should_not_show_the_player_row_when_nobody_is_signed_in', (
      tester,
    ) async {
      // Rule: API-03.
      // Arrange
      // Act
      await _openScreen(tester, [_lines()]);

      // Assert
      expect(find.byKey(const Key('player-row')), findsNothing);
    });
  });

  group('LeaderboardButton', () {
    testWidgets('should_open_the_leaderboard_when_tapped', (tester) async {
      // Rule: API-03.
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              actions: [
                LeaderboardButton(open: (_) => const Text('Leaderboard open')),
              ],
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.byKey(const Key('leaderboard')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Leaderboard open'), findsOneWidget);
    });
  });
}
