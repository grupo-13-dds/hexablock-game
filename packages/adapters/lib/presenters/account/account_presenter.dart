import 'package:application/i_use_case.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:application/use_cases/current_session.dart';
import 'package:application/use_cases/log_in_request.dart';
import 'package:application/use_cases/register_player_request.dart';
import 'package:domain/shared/optional.dart';

import 'account_view_model.dart';
import 'i_account_texts.dart';
import 'i_account_view.dart';

/// Shows who is signed in on this device, and signs a player in, registers
/// them or signs them out, on the account screen and the menu's account
/// button (API-01).
///
/// It runs every action through the use cases `main` gives it (AGENTS.md,
/// rule 9), so no view reaches the application layer, and it turns each
/// [RemoteFailure] into a plain message, so no view reads a failure, and an
/// action that throws instead of answering (a disk that cannot be written,
/// for example) ends as a plain message too, never as a view left busy;
/// the `LoggedUseCase` around that use case has logged it. The sign-ins it is given already sync the progress when they
/// succeed (`SyncProgressAfterSignInUseCase`, in `main`).
final class AccountPresenter {
  /// Creates the presenter that shows on [view], reading the session with
  /// [readSession], signing in with [login], registering with [register]
  /// and signing out with [signOut], its texts from [texts].
  AccountPresenter({
    required IUseCase<CurrentSession, Optional<String>> readSession,
    required IUseCase<LogInRequest, RemoteResult<SignedInPlayer>> login,
    required IUseCase<RegisterPlayerRequest, RemoteResult<SignedInPlayer>>
    register,
    required IUseCase<CurrentSession, Optional<String>> signOut,
    required IAccountView view,
    required IAccountTexts texts,
  }) : _readSession = readSession,
       _login = login,
       _register = register,
       _signOut = signOut,
       _view = view,
       _texts = texts;

  final IUseCase<CurrentSession, Optional<String>> _readSession;
  final IUseCase<LogInRequest, RemoteResult<SignedInPlayer>> _login;
  final IUseCase<RegisterPlayerRequest, RemoteResult<SignedInPlayer>> _register;
  final IUseCase<CurrentSession, Optional<String>> _signOut;
  final IAccountView _view;
  final IAccountTexts _texts;

  /// What was shown last: nobody signed in until the first [refresh].
  late AccountViewModel _shown = _signedOut('');

  /// Reads who is signed in and shows it; called when a view opens and when
  /// the player comes back to it.
  Future<void> refresh() => _guarded(() async {
    final session = await _readSession.execute(const CurrentSession());
    _showNow(
      session.fold(
        some: (username) => _signedIn(username, ''),
        none: () => _signedOut(''),
      ),
    );
  });

  /// Signs in the player registered with [email] and [password].
  Future<void> signIn({required String email, required String password}) =>
      _signInWith(
        () => _login.execute(LogInRequest(email: email, password: password)),
      );

  /// Registers a new player with [email], [username] and [password], who is
  /// signed in at once.
  Future<void> register({
    required String email,
    required String username,
    required String password,
  }) => _signInWith(
    () => _register.execute(
      RegisterPlayerRequest(
        email: email,
        username: username,
        password: password,
      ),
    ),
  );

  /// Signs the player out of this device.
  Future<void> signOut() => _guarded(() async {
    _showBusy();
    final session = await _signOut.execute(const CurrentSession());
    _showNow(
      session.fold(
        some: (username) => _signedIn(username, ''),
        none: () => _signedOut(_texts.signedOut),
      ),
    );
  });

  Future<void> _signInWith(
    Future<RemoteResult<SignedInPlayer>> Function() signIn,
  ) => _guarded(() async {
    _showBusy();
    final result = await signIn();
    _showNow(
      result.fold(
        onSuccess: (player) => _signedIn(player.username, _texts.signedIn),
        onFailure: (failure) => AccountViewModel(
          signedIn: _shown.signedIn,
          label: _shown.label,
          busy: false,
          message: _messageFor(failure),
        ),
      ),
    );
  });

  /// Runs [action]; when it throws, shows what was shown before, no longer
  /// busy, with a plain message. The failure is not logged here: the
  /// `LoggedUseCase` around the use case that threw already logged it.
  Future<void> _guarded(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      _showNow(
        AccountViewModel(
          signedIn: _shown.signedIn,
          label: _shown.label,
          busy: false,
          message: _texts.unexpected,
        ),
      );
    }
  }

  void _showBusy() => _showNow(
    AccountViewModel(
      signedIn: _shown.signedIn,
      label: _shown.label,
      busy: true,
      message: '',
    ),
  );

  void _showNow(AccountViewModel viewModel) {
    _shown = viewModel;
    _view.show(viewModel);
  }

  static AccountViewModel _signedIn(String username, String message) =>
      AccountViewModel(
        signedIn: true,
        label: username,
        busy: false,
        message: message,
      );

  AccountViewModel _signedOut(String message) => AccountViewModel(
    signedIn: false,
    label: _texts.signIn,
    busy: false,
    message: message,
  );

  /// The plain message of [failure]: by its kind, and for a refusal by the
  /// backend's stable code (its `{code, message}` errors); the backend's own
  /// message is for logs, as `RemoteFailure` says.
  String _messageFor(RemoteFailure failure) => switch (failure.kind) {
    RemoteFailureKind.offline => _texts.offline,
    RemoteFailureKind.unauthenticated => _texts.wrongCredentials,
    RemoteFailureKind.serverError => _texts.serverProblem,
    RemoteFailureKind.rejected => _refusalOf(failure.code),
  };

  /// What the player is told about the backend's refusal [code] for a
  /// sign-in or a registration.
  String _refusalOf(String code) => switch (code) {
    'EMAIL_ALREADY_REGISTERED' => _texts.emailTaken,
    'USERNAME_TAKEN' => _texts.usernameTaken,
    'WEAK_PASSWORD' => _texts.weakPassword,
    'INVALID_EMAIL' => _texts.invalidEmail,
    'INVALID_USERNAME' => _texts.invalidUsername,
    _ => _texts.refused,
  };
}
