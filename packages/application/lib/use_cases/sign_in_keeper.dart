import 'package:domain/shared/optional.dart';

import '../ports/access_token.dart';
import '../ports/i_logger.dart';
import '../ports/i_player_name_store.dart';
import '../ports/i_token_store.dart';
import '../ports/signed_in_player.dart';

/// Keeps a signed-in player's token and username together on the device: both
/// are kept, or the token kept before stays.
///
/// `LoginUseCase` and `RegisterPlayerUseCase` share it, so the two stores
/// never hold the token of one player and the name of another.
final class SignInKeeper {
  /// Creates the keeper, writing to [_tokens] and [_names], and logging
  /// into [_logger] a token that could not come back.
  const SignInKeeper(this._tokens, this._names, this._logger);

  final ITokenStore _tokens;
  final IPlayerNameStore _names;
  final ILogger _logger;

  /// Keeps the token and the username of [player].
  ///
  /// When keeping the username fails after the token was kept, the token kept
  /// before comes back (or none, when there was none) and the failure goes
  /// on. When that restoring fails too, its failure is contained and the
  /// first one is still the one that goes on.
  Future<void> keep(SignedInPlayer player) async {
    final before = await _tokens.read();
    await _tokens.keep(player.token);
    try {
      await _names.keep(player.username);
    } catch (_) {
      await _restore(before).catchError(
        (Object error) => _logger.log(
          'The token kept before could not come back: ${error.runtimeType}',
        ),
      );
      rethrow;
    }
  }

  Future<void> _restore(Optional<AccessToken> before) =>
      before.fold<Future<void>>(some: _tokens.keep, none: _tokens.clear);
}
