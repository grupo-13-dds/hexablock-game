import 'package:application/ports/i_player_name_store.dart';
import 'package:domain/shared/optional.dart';

/// A username store kept in memory, for tests.
final class FakePlayerNameStore implements IPlayerNameStore {
  /// Creates a store where nobody signed in.
  FakePlayerNameStore() : _name = const Optional.none();

  /// Creates a store that starts with [username] kept.
  FakePlayerNameStore.keeping(String username) : _name = Optional.of(username);

  Optional<String> _name;

  /// The username kept, or an empty text when none is, for assertions.
  String get kept => _name.fold(some: (name) => name, none: () => '');

  @override
  Future<Optional<String>> read() async => _name;

  @override
  Future<void> keep(String username) async => _name = Optional.of(username);

  @override
  Future<void> clear() async => _name = const Optional.none();
}
