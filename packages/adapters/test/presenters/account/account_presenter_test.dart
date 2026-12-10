import 'dart:io';

import 'package:adapters/presenters/account/account_presenter.dart';
import 'package:adapters/presenters/account/account_view_model.dart';
import 'package:adapters/presenters/account/i_account_view.dart';
import 'package:application/i_use_case.dart';
import 'package:application/ports/access_token.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:application/use_cases/current_session.dart';
import 'package:application/use_cases/log_in_request.dart';
import 'package:application/use_cases/register_player_request.dart';
import 'package:domain/shared/optional.dart';
import 'package:test/test.dart';
import '../../support/fake_texts.dart';

/// Keeps every view model the presenter shows.
final class _FakeView implements IAccountView {
  final List<AccountViewModel> shown = [];

  @override
  void show(AccountViewModel viewModel) => shown.add(viewModel);
}

/// A use case that answers [_answer] to any request, and keeps the requests.
final class _FakeUseCase<TInput, TOutput> implements IUseCase<TInput, TOutput> {
  _FakeUseCase(this._answer);

  final TOutput _answer;
  final List<TInput> requests = [];

  @override
  Future<TOutput> execute(TInput input) async {
    requests.add(input);
    return _answer;
  }
}

final _ana = SignedInPlayer(
  playerId: 'player-1',
  username: 'ana',
  token: AccessToken('token-for-player-1', DateTime.utc(2026, 12, 4)),
);

RemoteResult<SignedInPlayer> _failure(RemoteFailureKind kind, String code) =>
    RemoteResult.failure(RemoteFailure(kind, code: code, message: 'detail'));

/// A presenter over [view] whose login and registration both answer
/// [answer], whose session reads [session] and whose sign-out is [signOut].
AccountPresenter _presenter(
  _FakeView view,
  RemoteResult<SignedInPlayer> answer, {
  Optional<String> session = const Optional.none(),
  IUseCase<CurrentSession, Optional<String>> signOut = const _FakeNoSignOut(),
}) => AccountPresenter(
  texts: const FakeAccountTexts(),
  readSession: _FakeUseCase<CurrentSession, Optional<String>>(session),
  login: _FakeUseCase<LogInRequest, RemoteResult<SignedInPlayer>>(answer),
  register: _FakeUseCase<RegisterPlayerRequest, RemoteResult<SignedInPlayer>>(
    answer,
  ),
  signOut: signOut,
  view: view,
);

/// A use case that fails with a storage error, as a full disk would.
final class _FakeFailingUseCase<TInput, TOutput>
    implements IUseCase<TInput, TOutput> {
  const _FakeFailingUseCase();

  @override
  Future<TOutput> execute(TInput input) async =>
      throw const FileSystemException('disk full');
}

/// A sign-out that does nothing, for the tests that never sign out.
final class _FakeNoSignOut
    implements IUseCase<CurrentSession, Optional<String>> {
  const _FakeNoSignOut();

  @override
  Future<Optional<String>> execute(CurrentSession input) async =>
      const Optional.none();
}

void main() {
  group('AccountPresenter', () {
    test('should_show_the_username_when_a_player_is_signed_in', () async {
      // Rule: API-01.
      // Arrange
      final view = _FakeView();
      final presenter = _presenter(
        view,
        RemoteResult.success(_ana),
        session: const Optional.of('ana'),
      );

      // Act
      await presenter.refresh();

      // Assert
      expect([view.shown.last.signedIn, view.shown.last.label], [true, 'ana']);
    });

    test('should_offer_to_sign_in_when_nobody_is_signed_in', () async {
      // Rule: API-01.
      // Arrange
      final view = _FakeView();
      final presenter = _presenter(view, RemoteResult.success(_ana));

      // Act
      await presenter.refresh();

      // Assert
      expect(
        [view.shown.last.signedIn, view.shown.last.label],
        [false, 'Sign in'],
      );
    });

    test('should_show_the_player_when_the_sign_in_succeeds', () async {
      // Rule: API-01.
      // Arrange
      final view = _FakeView();
      final presenter = _presenter(view, RemoteResult.success(_ana));

      // Act
      await presenter.signIn(email: 'ana@example.com', password: 'secret-123');

      // Assert
      expect([view.shown.last.signedIn, view.shown.last.label], [true, 'ana']);
    });

    test('should_show_busy_first_when_a_sign_in_starts', () async {
      // Rule: API-01.
      // Arrange
      final view = _FakeView();
      final presenter = _presenter(view, RemoteResult.success(_ana));

      // Act
      await presenter.signIn(email: 'ana@example.com', password: 'secret-123');

      // Assert
      expect([for (final shown in view.shown) shown.busy], [true, false]);
    });

    test(
      'should_say_the_password_is_wrong_when_the_login_is_refused',
      () async {
        // Rule: API-01.
        // Arrange
        final view = _FakeView();
        final presenter = _presenter(
          view,
          _failure(RemoteFailureKind.unauthenticated, 'INVALID_CREDENTIALS'),
        );

        // Act
        await presenter.signIn(email: 'ana@example.com', password: 'wrong');

        // Assert
        expect(view.shown.last.message, 'Wrong email or password.');
      },
    );

    test('should_say_the_server_is_unreachable_when_offline', () async {
      // Rule: API-01.
      // Arrange
      final view = _FakeView();
      final presenter = _presenter(
        view,
        _failure(RemoteFailureKind.offline, 'NETWORK_UNREACHABLE'),
      );

      // Act
      await presenter.signIn(email: 'ana@example.com', password: 'secret-123');

      // Assert
      expect(
        view.shown.last.message,
        'Cannot reach the server. Check the connection and try again.',
      );
    });

    test(
      'should_say_the_email_is_taken_when_the_registration_is_refused',
      () async {
        // Rule: API-01.
        // Arrange
        final view = _FakeView();
        final presenter = _presenter(
          view,
          _failure(RemoteFailureKind.rejected, 'EMAIL_ALREADY_REGISTERED'),
        );

        // Act
        await presenter.register(
          email: 'ana@example.com',
          username: 'ana',
          password: 'secret-123',
        );

        // Assert
        expect(view.shown.last.message, 'That email is already registered.');
      },
    );

    test(
      'should_say_the_username_is_taken_when_the_registration_is_refused',
      () async {
        // Rule: API-01.
        // Arrange
        final view = _FakeView();
        final presenter = _presenter(
          view,
          _failure(RemoteFailureKind.rejected, 'USERNAME_TAKEN'),
        );

        // Act
        await presenter.register(
          email: 'ana@example.com',
          username: 'ana',
          password: 'secret-123',
        );

        // Assert
        expect(view.shown.last.message, 'That username is already taken.');
      },
    );

    test('should_stay_signed_out_when_the_sign_in_fails', () async {
      // Rule: API-01.
      // Arrange
      final view = _FakeView();
      final presenter = _presenter(
        view,
        _failure(RemoteFailureKind.serverError, 'HTTP_500'),
      );

      // Act
      await presenter.signIn(email: 'ana@example.com', password: 'secret-123');

      // Assert
      expect(view.shown.last.signedIn, isFalse);
    });

    test('should_send_the_fields_when_a_player_registers', () async {
      // Rule: API-01.
      // Arrange
      final register =
          _FakeUseCase<RegisterPlayerRequest, RemoteResult<SignedInPlayer>>(
            RemoteResult.success(_ana),
          );
      final presenter = AccountPresenter(
        texts: const FakeAccountTexts(),
        readSession: _FakeUseCase<CurrentSession, Optional<String>>(
          const Optional.none(),
        ),
        login: _FakeUseCase<LogInRequest, RemoteResult<SignedInPlayer>>(
          RemoteResult.success(_ana),
        ),
        register: register,
        signOut: const _FakeNoSignOut(),
        view: _FakeView(),
      );

      // Act
      await presenter.register(
        email: 'ana@example.com',
        username: 'ana',
        password: 'secret-123',
      );

      // Assert
      final sent = register.requests.single;
      expect(
        [sent.email, sent.username, sent.password],
        ['ana@example.com', 'ana', 'secret-123'],
      );
    });

    test('should_show_nobody_signed_in_when_the_player_signs_out', () async {
      // Rule: API-01.
      // Arrange
      final view = _FakeView();
      final signOut = _FakeUseCase<CurrentSession, Optional<String>>(
        const Optional.none(),
      );
      final presenter = _presenter(
        view,
        RemoteResult.success(_ana),
        session: const Optional.of('ana'),
        signOut: signOut,
      );
      await presenter.refresh();

      // Act
      await presenter.signOut();

      // Assert
      expect(signOut.requests, hasLength(1));
      expect(
        [view.shown.last.signedIn, view.shown.last.label],
        [false, 'Sign in'],
      );
    });

    test(
      'should_still_show_the_player_when_the_sign_out_did_not_forget_them',
      () async {
        // Rule: API-01.
        // Arrange: the stores still hold the player after the sign-out.
        final view = _FakeView();
        final presenter = _presenter(
          view,
          RemoteResult.success(_ana),
          signOut: _FakeUseCase<CurrentSession, Optional<String>>(
            const Optional.of('ana'),
          ),
        );

        // Act
        await presenter.signOut();

        // Assert
        expect(view.shown.last.signedIn, isTrue);
      },
    );

    test('should_stop_being_busy_when_the_sign_in_throws', () async {
      // Rule: API-01.
      // Arrange
      final view = _FakeView();
      final presenter = AccountPresenter(
        texts: const FakeAccountTexts(),
        readSession: _FakeUseCase<CurrentSession, Optional<String>>(
          const Optional.none(),
        ),
        login:
            const _FakeFailingUseCase<
              LogInRequest,
              RemoteResult<SignedInPlayer>
            >(),
        register:
            _FakeUseCase<RegisterPlayerRequest, RemoteResult<SignedInPlayer>>(
              RemoteResult.success(_ana),
            ),
        signOut: const _FakeNoSignOut(),
        view: view,
      );

      // Act
      await presenter.signIn(email: 'ana@example.com', password: 'secret-123');

      // Assert
      expect(view.shown.last.busy, isFalse);
      expect(view.shown.last.message, 'Something went wrong. Try again.');
    });

    test('should_stop_being_busy_when_the_sign_out_throws', () async {
      // Rule: API-01.
      // Arrange
      final view = _FakeView();
      final presenter = _presenter(
        view,
        RemoteResult.success(_ana),
        signOut: const _FakeFailingUseCase<CurrentSession, Optional<String>>(),
      );

      // Act
      await presenter.signOut();

      // Assert
      expect(view.shown.last.busy, isFalse);
      expect(view.shown.last.message, 'Something went wrong. Try again.');
    });

    test('should_stop_being_busy_when_reading_the_session_throws', () async {
      // Rule: API-01.
      // Arrange
      final view = _FakeView();
      final presenter = AccountPresenter(
        texts: const FakeAccountTexts(),
        readSession:
            const _FakeFailingUseCase<CurrentSession, Optional<String>>(),
        login: _FakeUseCase<LogInRequest, RemoteResult<SignedInPlayer>>(
          RemoteResult.success(_ana),
        ),
        register:
            _FakeUseCase<RegisterPlayerRequest, RemoteResult<SignedInPlayer>>(
              RemoteResult.success(_ana),
            ),
        signOut: const _FakeNoSignOut(),
        view: view,
      );

      // Act
      await presenter.refresh();

      // Assert
      expect(view.shown.last.busy, isFalse);
      expect(view.shown.last.message, 'Something went wrong. Try again.');
    });
  });
}
