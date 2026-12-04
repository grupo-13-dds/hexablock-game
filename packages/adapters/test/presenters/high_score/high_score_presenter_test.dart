import 'package:adapters/presenters/high_score/high_score_presenter.dart';
import 'package:adapters/presenters/high_score/i_high_score_view.dart';
import 'package:application/i_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

void main() {
  group('HighScorePresenter', () {
    test('should_show_the_kept_best_score_when_refreshed', () async {
      // Rule: APP-04.
      // Arrange
      final load = _FakeLoadProgress(
        Progress(
          bests: {
            LevelId.none: const GameResult(900, false, Duration(minutes: 3)),
          },
        ),
      );
      final view = _FakeHighScoreView();
      final presenter = HighScorePresenter(load, const GameId('lines'), view);

      // Act
      await presenter.refresh();

      // Assert
      expect(load.asked, [const GameId('lines')]);
      expect(view.shown, [900]);
    });

    test('should_show_zero_when_no_match_was_kept', () async {
      // Rule: APP-04.
      // Arrange
      final view = _FakeHighScoreView();
      final presenter = HighScorePresenter(
        _FakeLoadProgress(Progress()),
        const GameId('merge'),
        view,
      );

      // Act
      await presenter.refresh();

      // Assert
      expect(view.shown, [0]);
    });
  });
}

/// Gives back [progress] for any game, and records the games asked for.
final class _FakeLoadProgress implements IUseCase<GameId, Progress> {
  _FakeLoadProgress(this.progress);

  final Progress progress;
  final List<GameId> asked = [];

  @override
  Future<Progress> execute(GameId input) async {
    asked.add(input);
    return progress;
  }
}

/// Records every best score it is shown.
final class _FakeHighScoreView implements IHighScoreView {
  final List<int> shown = [];

  @override
  void showBest(int score) => shown.add(score);
}
