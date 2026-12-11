import 'package:application/ports/i_pending_saves.dart';
import 'package:application/ports/pending_save.dart';
import 'package:domain/engine/game_result.dart';

/// One game's results whose save failed, kept in memory while the app runs
/// (APP-09).
///
/// Closing the app forgets them, as before this store existed; a store
/// that keeps them on the device would be another adapter of the same port.
/// `main` builds one per game and gives it to that game's
/// `RetryProgressSaveUseCase` and `SavePendingProgressUseCase`. A
/// [PendingSave] is found again by the object [all] gave out, so a save
/// that was already saved or given up is ignored.
final class InMemoryPendingSaves implements IPendingSaves {
  final List<PendingSave> _saves = [];

  @override
  bool get hasPending => _saves.isNotEmpty;

  @override
  Future<void> add(GameResult result) async => _saves.add(PendingSave(result));

  @override
  Future<List<PendingSave>> all() async => List.unmodifiable(_saves);

  @override
  Future<void> saved(PendingSave save) async => _saves.remove(save);

  @override
  Future<void> failed(PendingSave save) async {
    final at = _saves.indexOf(save);
    if (at < 0) return;
    _saves[at] = PendingSave(save.result, failures: save.failures + 1);
  }

  @override
  Future<void> forget(PendingSave save) async => _saves.remove(save);
}
