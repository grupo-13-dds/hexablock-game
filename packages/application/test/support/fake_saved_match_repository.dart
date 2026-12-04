import 'package:application/ports/i_saved_match_repository.dart';
import 'package:domain/engine/saved_match.dart';
import 'package:domain/shared/optional.dart';

/// A saved-match port kept in memory: it holds the last record saved, and
/// records every save and clear in [calls].
final class FakeSavedMatchRepository<TMove, TState>
    implements ISavedMatchRepository<TMove, TState> {
  /// Creates the port holding [kept] (nothing by default).
  FakeSavedMatchRepository({
    Optional<SavedMatch<TMove, TState>> kept = const Optional.none(),
  }) : _kept = kept;

  Optional<SavedMatch<TMove, TState>> _kept;

  /// Every record saved, in order.
  final List<SavedMatch<TMove, TState>> saved = [];

  /// 'save' and 'clear', in the order they were called.
  final List<String> calls = [];

  @override
  Future<Optional<SavedMatch<TMove, TState>>> load() async => _kept;

  @override
  Future<void> save(SavedMatch<TMove, TState> savedMatch) async {
    calls.add('save');
    saved.add(savedMatch);
    _kept = Optional.of(savedMatch);
  }

  @override
  Future<void> clear() async {
    calls.add('clear');
    _kept = const Optional.none();
  }
}
