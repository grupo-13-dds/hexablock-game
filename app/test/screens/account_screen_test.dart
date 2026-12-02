import 'package:adapters/presenters/account/account_presenter.dart';
import 'package:adapters/presenters/account/i_account_view.dart';
import 'package:application/i_use_case.dart';
import 'package:application/ports/i_logger.dart';
import 'package:application/ports/access_token.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:application/use_cases/current_session.dart';
import 'package:application/use_cases/log_in_request.dart';
import 'package:application/use_cases/register_player_request.dart';
import 'package:domain/shared/optional.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/screens/account_screen.dart';
import 'package:hexablock/widgets/account_button.dart';

/// A logger that keeps every message, for a test to read.
final class _FakeLogger implements ILogger {
  final List<String> messages = [];

  @override
  void log(String message) => messages.add(message);
}

/// A session kept in memory: the sign-ins keep the player they answer, and
/// the sign-out forgets them.
final class _FakeAccount {
  _FakeAccount(this.answer, {this.signedIn = const Optional.none()});

  /// What every sign-in and registration answers.
  final RemoteResult<SignedInPlayer> answer;

  /// Who is signed in now.
  Optional<String> signedIn;

  /// The requests of the sign-ins, as `login <email>` or `register <name>`.
  final List<String> calls = [];

  AccountPresenter presenterFor(IAccountView view) => AccountPresenter(
    readSession: _FakeUseCase((_) async => signedIn),
    login: _FakeUseCase<LogInRequest, RemoteResult<SignedInPlayer>>((
      request,
    ) async {
      calls.add('login ${request.email}');
      return _keep(answer);
    }),
    register: _FakeUseCase<RegisterPlayerRequest, RemoteResult<SignedInPlayer>>(
      (request) async {
        calls.add('register ${request.username}');
        return _keep(answer);
      },
    ),
    signOut: _FakeUseCase<CurrentSession, void>(
      (_) async => signedIn = const Optional.none(),
    ),
    view: view,
    logger: _FakeLogger(),
  );

  RemoteResult<SignedInPlayer> _keep(RemoteResult<SignedInPlayer> result) {
    result.fold(
      onSuccess: (player) => signedIn = Optional.of(player.username),
      onFailure: (_) {},
    );
    return result;
  }
}

/// A use case that runs [_run].
final class _FakeUseCase<TInput, TOutput> implements IUseCase<TInput, TOutput> {
  _FakeUseCase(this._run);

  final Future<TOutput> Function(TInput input) _run;

  @override
  Future<TOutput> execute(TInput input) => _run(input);
}

final _ana = RemoteResult.success(
  SignedInPlayer(
    playerId: 'player-1',
    username: 'ana',
    token: AccessToken('token-for-player-1', DateTime.utc(2026, 12, 4)),
  ),
);

Future<void> _openScreen(WidgetTester tester, _FakeAccount account) async {
  await tester.pumpWidget(
    MaterialApp(home: AccountScreen(presenterFor: account.presenterFor)),
  );
  await tester.pumpAndSettle();
}

Future<void> _fillAndSubmit(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('email')), 'ana@example.com');
  await tester.enterText(find.byKey(const Key('password')), 'secret-123');
  await tester.tap(find.byKey(const Key('submit')));
  await tester.pumpAndSettle();
}

void main() {
  group('AccountScreen', () {
    testWidgets('should_clear_the_password_when_the_player_signs_out', (
      tester,
    ) async {
      // Rule: API-01.
      // Arrange
      final account = _FakeAccount(_ana);
      await _openScreen(tester, account);
      await _fillAndSubmit(tester);

      // Act
      await tester.tap(find.byKey(const Key('sign-out')));
      await tester.pumpAndSettle();

      // Assert
      final password = tester.widget<TextField>(
        find.byKey(const Key('password')),
      );
      expect(password.controller!.text, isEmpty);
    });

    testWidgets('should_not_suggest_or_correct_when_the_password_is_typed', (
      tester,
    ) async {
      // Rule: API-01.
      // Arrange
      await _openScreen(tester, _FakeAccount(_ana));

      // Act
      final password = tester.widget<TextField>(
        find.byKey(const Key('password')),
      );

      // Assert
      expect(password.autocorrect, isFalse);
      expect(password.enableSuggestions, isFalse);
    });

    testWidgets('should_show_the_sign_in_form_when_nobody_is_signed_in', (
      tester,
    ) async {
      // Rule: API-01.
      // Arrange
      // Act
      await _openScreen(tester, _FakeAccount(_ana));

      // Assert
      expect(find.byKey(const Key('email')), findsOneWidget);
      expect(find.byKey(const Key('username')), findsNothing);
    });

    testWidgets('should_name_the_player_when_the_sign_in_succeeds', (
      tester,
    ) async {
      // Rule: API-01.
      // Arrange
      final account = _FakeAccount(_ana);
      await _openScreen(tester, account);

      // Act
      await _fillAndSubmit(tester);

      // Assert
      expect(account.calls, ['login ana@example.com']);
      expect(find.text('Signed in as ana'), findsOneWidget);
    });

    testWidgets('should_show_the_message_when_the_password_is_wrong', (
      tester,
    ) async {
      // Rule: API-01.
      // Arrange
      final account = _FakeAccount(
        RemoteResult.failure(
          const RemoteFailure(
            RemoteFailureKind.unauthenticated,
            code: 'INVALID_CREDENTIALS',
            message: 'The email or the password is wrong.',
          ),
        ),
      );
      await _openScreen(tester, account);

      // Act
      await _fillAndSubmit(tester);

      // Assert
      expect(find.text('Wrong email or password.'), findsOneWidget);
      expect(find.byKey(const Key('email')), findsOneWidget);
    });

    testWidgets('should_register_with_the_username_when_creating_an_account', (
      tester,
    ) async {
      // Rule: API-01.
      // Arrange
      final account = _FakeAccount(_ana);
      await _openScreen(tester, account);
      await tester.tap(find.byKey(const Key('switch-form')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('username')), 'ana');

      // Act
      await _fillAndSubmit(tester);

      // Assert
      expect(account.calls, ['register ana']);
    });

    testWidgets('should_show_the_form_again_when_the_player_signs_out', (
      tester,
    ) async {
      // Rule: API-01.
      // Arrange
      final account = _FakeAccount(_ana, signedIn: const Optional.of('ana'));
      await _openScreen(tester, account);

      // Act
      await tester.tap(find.byKey(const Key('sign-out')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byKey(const Key('email')), findsOneWidget);
      expect(find.text('Signed out.'), findsOneWidget);
    });
  });

  group('AccountButton', () {
    Future<void> openButton(WidgetTester tester, _FakeAccount account) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              actions: [
                AccountButton(
                  presenterFor: account.presenterFor,
                  open: (_) =>
                      AccountScreen(presenterFor: account.presenterFor),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should_cut_the_name_short_when_the_username_is_long', (
      tester,
    ) async {
      // Rule: API-01.
      // Arrange
      final account = _FakeAccount(
        _ana,
        signedIn: Optional.of('a-very-long-username-that-does-not-fit-the-bar'),
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 120,
              child: AccountButton(
                presenterFor: account.presenterFor,
                open: (_) => AccountScreen(presenterFor: account.presenterFor),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      final label = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('account')),
          matching: find.byType(Text),
        ),
      );
      expect(label.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });

    testWidgets('should_say_sign_in_when_nobody_is_signed_in', (tester) async {
      // Rule: API-01.
      // Arrange
      // Act
      await openButton(tester, _FakeAccount(_ana));

      // Assert
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('should_name_the_player_when_one_is_signed_in', (tester) async {
      // Rule: API-01.
      // Arrange
      // Act
      await openButton(
        tester,
        _FakeAccount(_ana, signedIn: const Optional.of('ana')),
      );

      // Assert
      expect(find.text('ana'), findsOneWidget);
    });

    testWidgets('should_name_the_player_when_they_come_back_signed_in', (
      tester,
    ) async {
      // Rule: API-01.
      // Arrange
      await openButton(tester, _FakeAccount(_ana));
      await tester.tap(find.byKey(const Key('account')));
      await tester.pumpAndSettle();
      await _fillAndSubmit(tester);

      // Act
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('ana'), findsOneWidget);
    });
  });
}
