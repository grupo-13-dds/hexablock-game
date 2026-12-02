import 'package:domain/shared/optional.dart';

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
///
/// It gives back who is signed in once it is done, read again through
/// [_readSession] (`ReadSessionUseCase`), the same answer the account screen
/// shows when it opens: nobody, unless the stores did not forget. So the
/// screen shows what the device holds, not what the sign-out meant to do,
/// and the log line of the `LoggedUseCase` around it says `none`.
final class SignOutUseCase
    implements IUseCase<CurrentSession, Optional<String>> {
  /// Creates the use case, clearing [_tokens] and [_names], then reading
  /// the session with [_readSession].
  const SignOutUseCase(this._tokens, this._names, this._readSession);

  final ITokenStore _tokens;
  final IPlayerNameStore _names;
  final IUseCase<CurrentSession, Optional<String>> _readSession;

  @override
  Future<Optional<String>> execute(CurrentSession input) async {
    await _tokens.clear();
    await _names.clear();
    return _readSession.execute(input);
  }
}
