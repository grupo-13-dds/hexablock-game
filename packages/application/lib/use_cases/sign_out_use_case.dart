import '../i_use_case.dart';
import '../ports/i_player_name_store.dart';
import '../ports/i_token_store.dart';
import 'current_session.dart';

/// Signs the player out of this device: it forgets their token and their
/// username (API-01).
///
/// The backend issues a JWT and has no logout route, so signing out is only
/// forgetting the token here; the token stays valid on the backend until it
/// expires. The progress saved on the device stays, and playing goes on
/// without sync.
final class SignOutUseCase implements IUseCase<CurrentSession, void> {
  /// Creates the use case, clearing [_tokens] and [_names].
  const SignOutUseCase(this._tokens, this._names);

  final ITokenStore _tokens;
  final IPlayerNameStore _names;

  @override
  Future<void> execute(CurrentSession input) async {
    await _tokens.clear();
    await _names.clear();
  }
}
