import 'dart:io';

import 'package:adapters/repositories/json_file_progress_repository.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

void main() {
  group('JsonFileProgressRepository', () {
    const fit = GameId('fit');
    const lines = GameId('lines');
    late Directory folder;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('hexablock_progress_');
    });

    tearDown(() async {
      await folder.delete(recursive: true);
    });

    test('should_give_empty_progress_when_no_file_was_saved', () async {
      // Arrange
      final repository = JsonFileProgressRepository(folder.path);

      // Act
      final progress = await repository.load(fit);

      // Assert
      expect(progress.bests, isEmpty);
    });

    test(
      'should_give_back_the_saved_progress_when_a_new_store_reads_the_folder',
      () async {
        // Arrange
        await JsonFileProgressRepository(
          folder.path,
        ).save(fit, _fitBest(stars: 2, milliseconds: 41200));
        final afterRestart = JsonFileProgressRepository(folder.path);

        // Act
        final progress = await afterRestart.load(fit);

        // Assert
        final best = progress.bests[LevelId('fit-01')];
        expect(
          [best?.score, best?.won, best?.elapsed.inMilliseconds],
          [2, true, 41200],
        );
      },
    );

    test('should_replace_the_old_progress_when_saved_again', () async {
      // Arrange
      final repository = JsonFileProgressRepository(folder.path);
      await repository.save(fit, _fitBest(stars: 2, milliseconds: 41200));
      await repository.save(fit, _fitBest(stars: 3, milliseconds: 50000));

      // Act
      final progress = await repository.load(fit);

      // Assert
      expect(progress.scoreFor(LevelId('fit-01')), 3);
    });

    test('should_keep_each_game_apart_when_two_games_are_saved', () async {
      // Arrange
      final repository = JsonFileProgressRepository(folder.path);
      await repository.save(fit, _fitBest(stars: 2, milliseconds: 41200));
      await repository.save(lines, Progress());

      // Act
      final progress = await repository.load(fit);

      // Assert
      expect(progress.scoreFor(LevelId('fit-01')), 2);
    });

    test('should_create_the_folder_when_it_does_not_exist_yet', () async {
      // Arrange
      final missing = '${folder.path}${Platform.pathSeparator}progress';
      final repository = JsonFileProgressRepository(missing);

      // Act
      await repository.save(fit, _fitBest(stars: 1, milliseconds: 9000));

      // Assert
      expect((await repository.load(fit)).scoreFor(LevelId('fit-01')), 1);
    });

    test('should_throw_format_exception_when_the_file_is_unreadable', () async {
      // Rule: APP-09.
      // Arrange
      final repository = JsonFileProgressRepository(folder.path);
      await repository.save(fit, _fitBest(stars: 1, milliseconds: 9000));
      for (final file in folder.listSync().whereType<File>()) {
        file.writeAsStringSync('{broken');
      }

      // Act
      Future<Progress> act() => repository.load(fit);

      // Assert
      await expectLater(act, throwsFormatException);
    });

    test('should_keep_the_last_progress_when_saves_overlap', () async {
      // Rule: APP-09.
      // Arrange
      final repository = JsonFileProgressRepository(folder.path);

      // Act
      await Future.wait([
        for (var stars = 1; stars <= 3; stars++)
          repository.save(fit, _fitBest(stars: stars, milliseconds: 9000)),
      ]);

      // Assert
      expect((await repository.load(fit)).scoreFor(LevelId('fit-01')), 3);
    });

    test('should_read_after_the_pending_saves_when_loaded_at_once', () async {
      // Rule: APP-09.
      // Arrange
      final repository = JsonFileProgressRepository(folder.path);

      // Act
      final results = await Future.wait([
        repository.save(fit, _fitBest(stars: 2, milliseconds: 9000)),
        repository.load(fit),
      ]);

      // Assert
      expect((results.last as Progress).scoreFor(LevelId('fit-01')), 2);
    });

    test('should_save_what_the_change_answers_when_updating', () async {
      // Rule: APP-09.
      // Arrange
      final repository = JsonFileProgressRepository(folder.path);
      await repository.save(fit, _fitBest(stars: 1, milliseconds: 9000));

      // Act
      final updated = await repository.update(
        fit,
        (saved) => _fitBest(stars: 3, milliseconds: 9000),
      );

      // Assert
      expect(updated.scoreFor(LevelId('fit-01')), 3);
      expect((await repository.load(fit)).scoreFor(LevelId('fit-01')), 3);
    });

    test('should_keep_a_save_made_before_when_an_update_follows', () async {
      // Rule: APP-09.
      // Arrange
      final repository = JsonFileProgressRepository(folder.path);

      // Act
      final results = await Future.wait([
        repository.save(fit, _fitBest(stars: 2, milliseconds: 9000)),
        repository.update(
          fit,
          (saved) => Progress(
            bests: {
              ...saved.bests,
              LevelId('fit-02'): GameResult(
                1,
                true,
                const Duration(seconds: 5),
                levelId: LevelId('fit-02'),
              ),
            },
          ),
        ),
      ]);

      // Assert
      final progress = results.last as Progress;
      expect(progress.scoreFor(LevelId('fit-01')), 2);
      expect(progress.scoreFor(LevelId('fit-02')), 1);
    });

    test('should_go_on_saving_when_an_earlier_load_failed', () async {
      // Rule: APP-09.
      // Arrange
      final repository = JsonFileProgressRepository(folder.path);
      await repository.save(fit, _fitBest(stars: 1, milliseconds: 9000));
      for (final file in folder.listSync().whereType<File>()) {
        file.writeAsStringSync('{broken');
      }
      final failed = repository.load(fit).then<void>((_) {}, onError: (_) {});

      // Act
      await Future.wait([
        failed,
        repository.save(fit, _fitBest(stars: 3, milliseconds: 9000)),
      ]);

      // Assert
      expect((await repository.load(fit)).scoreFor(LevelId('fit-01')), 3);
    });
  });
}

Progress _fitBest({required int stars, required int milliseconds}) => Progress(
  bests: {
    LevelId('fit-01'): GameResult(
      stars,
      true,
      Duration(milliseconds: milliseconds),
      levelId: LevelId('fit-01'),
    ),
  },
);
