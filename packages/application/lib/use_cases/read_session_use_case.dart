import 'package:domain/shared/optional.dart';

import '../i_use_case.dart';
import '../ports/i_player_name_store.dart';
import '../ports/i_token_store.dart';
import 'current_session.dart';

/// Tells who is signed in on this device: the username of the player whose
/// token is kept, or nothing when nobody is (API-01).
///
/// One class for every game: a player signs in once for the whole suite. It
/// asks no backend, so the menu names the player offline too. The token
/// decides: with no token kept (never signed in, signed out, or forgotten
/// after the backend refused it) nobody is signed in, whatever name is
/// kept; a token with no name kept also reads as nobody, so the player
/// signs in again and both are kept anew.
final class ReadSessionUseCase
    implements IUseCase<CurrentSession, Optional<String>> {
  /// Creates the use case, reading the token from [_tokens] and the name
  /// from [_names].
  const ReadSessionUseCase(this._tokens, this._names);

  final ITokenStore _tokens;
  final IPlayerNameStore _names;

  @override
  Future<Optional<String>> execute(CurrentSession input) async {
    final token = await _tokens.read();
    return token.fold(
      some: (_) => _names.read(),
      none: () => const Optional.none(),
    );
  }
}
