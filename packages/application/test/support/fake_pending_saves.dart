import 'package:application/ports/i_pending_saves.dart';
import 'package:application/ports/pending_save.dart';
import 'package:domain/engine/game_result.dart';

/// An in-memory store of pending saves for the tests, as the app's own
/// adapter keeps them.
final class FakePendingSaves implements IPendingSaves {
  final List<PendingSave> _saves = [];

  @override
  bool get hasPending => _saves.isNotEmpty;

  /// The results waiting, oldest first.
  List<GameResult> get results => [for (final save in _saves) save.result];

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
