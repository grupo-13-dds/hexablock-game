import 'package:application/ports/i_progress_repository.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';

/// A progress store kept in memory: each game's progress lives until the
/// app closes.
///
/// For integration tests that run the use cases end to end without files
/// (TST-05). `Progress` is immutable, so the store keeps the object it is
/// given and hands the same one back.
final class InMemoryProgressRepository implements IProgressRepository {
  final Map<GameId, Progress> _saved = {};

  @override
  Future<Progress> load(GameId gameId) async => _saved[gameId] ?? Progress();

  @override
  Future<void> save(GameId gameId, Progress progress) async {
    _saved[gameId] = progress;
  }
}
