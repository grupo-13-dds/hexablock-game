import 'package:application/ports/i_progress_repository.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';

/// A progress store kept in memory, for tests (TST-05).
final class FakeProgressRepository implements IProgressRepository {
  final Map<GameId, Progress> _saved = {};

  /// How many times a progress was saved.
  int saves = 0;

  @override
  Future<Progress> load(GameId gameId) async => _saved[gameId] ?? Progress();

  @override
  Future<void> save(GameId gameId, Progress progress) async {
    saves++;
    _saved[gameId] = progress;
  }

  @override
  Future<Progress> update(
    GameId gameId,
    Progress Function(Progress saved) change,
  ) async {
    final saved = _saved[gameId] ?? Progress();
    final changed = change(saved);
    if (!identical(changed, saved)) {
      saves++;
      _saved[gameId] = changed;
    }
    return changed;
  }
}
