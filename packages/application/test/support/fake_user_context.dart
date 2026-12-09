import 'package:application/ports/i_user_context.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:domain/shared/optional.dart';

/// A user context kept in memory, for tests.
final class FakeUserContext implements IUserContext {
  /// Creates a context where nobody signed in.
  FakeUserContext() : _player = const Optional.none();

  /// Creates a context that starts with [player] signed in.
  FakeUserContext.keeping(SignedInPlayer player)
    : _player = Optional.of(player);

  Optional<SignedInPlayer> _player;

  /// The username of the player kept, or `none` when nobody signed in.
  String get keptName =>
      _player.fold(some: (player) => player.username, none: () => 'none');

  @override
  Future<void> keep(SignedInPlayer player) async =>
      _player = Optional.of(player);
}
