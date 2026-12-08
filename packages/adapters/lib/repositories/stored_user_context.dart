import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_player_name_store.dart';
import 'package:application/ports/i_token_store.dart';
import 'package:application/ports/i_user_context.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:domain/shared/optional.dart';

/// The user context kept in the device's token and name stores: both are
/// kept, or the token kept before stays.
///
/// Adapter of the `IUserContext` port, so the two stores never hold the
/// token of one player and the name of another.
final class StoredUserContext implements IUserContext {
  /// Creates the context, writing to [_tokens] and [_names].
  const StoredUserContext(this._tokens, this._names);

  final ITokenStore _tokens;
  final IPlayerNameStore _names;

  /// Keeps the token and the username of [player].
  ///
  /// When keeping the username fails after the token was kept, the token kept
  /// before comes back (or none, when there was none) and the failure goes
  /// on. When that restoring fails too, its failure goes on instead: a token
  /// of one player kept beside the name of another is the worse problem.
  @override
  Future<void> keep(SignedInPlayer player) async {
    final before = await _tokens.read();
    await _tokens.keep(player.token);
    try {
      await _names.keep(player.username);
    } catch (_) {
      await _restore(before);
      rethrow;
    }
  }

  Future<void> _restore(Optional<AccessToken> before) =>
      before.fold<Future<void>>(some: _tokens.keep, none: _tokens.clear);
}
