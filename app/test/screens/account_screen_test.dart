import 'dart:async';

import 'package:adapters/presenters/account/account_presenter.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/l10n/localized_texts.dart';
import 'package:hexablock/screens/account_screen.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/account_button.dart';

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
    texts: LocalizedTexts(ValueNotifier(const Locale('en'))),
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
    signOut: _FakeUseCase<CurrentSession, Optional<String>>(
      (_) async => signedIn = const Optional.none(),
    ),
    view: view,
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

/// The look with its effects off, so the floor stands still and
/// `pumpAndSettle` ends.
final GameTheme _still = GameTheme.neonArcade.withEffects(ValueNotifier(false));

final _ana = RemoteResult.success(
  SignedInPlayer(
    playerId: 'player-1',
    username: 'ana',
    token: AccessToken('token-for-player-1', DateTime.utc(2026, 12, 4)),
  ),
);

/// A presenter whose session read answers only when [session] does; it
/// never signs anybody in.
AccountPresenter _waitingPresenter(
  IAccountView view,
  Future<Optional<String>> session,
) => AccountPresenter(
  readSession: _FakeUseCase((_) => session),
  texts: LocalizedTexts(ValueNotifier(const Locale('en'))),
  login: _FakeUseCase((_) async => _ana),
  register: _FakeUseCase((_) async => _ana),
  signOut: _FakeUseCase((_) async => const Optional<String>.none()),
  view: view,
);

Future<void> _openScreen(WidgetTester tester, _FakeAccount account) async {
  await tester.pumpWidget(
    MaterialApp(
      home: AccountScreen(look: _still, presenterFor: account.presenterFor),
    ),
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
      expect(
        find.descendant(
          of: find.byKey(const Key('signed-in')),
          matching: find.text('ana'),
        ),
        findsOneWidget,
      );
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
    testWidgets('should_show_the_skeleton_when_the_session_is_being_read', (
      tester,
    ) async {
      // Rule: API-01.
      // Arrange
      final session = Completer<Optional<String>>();

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: AccountScreen(
            look: _still,
            presenterFor: (view) => _waitingPresenter(view, session.future),
          ),
        ),
      );

      // Assert
      expect(
        [
          find.byKey(const Key('skeleton')).evaluate().length,
          find.byKey(const Key('email')).evaluate().length,
        ],
        [1, 0],
      );
    });

    testWidgets(
      'should_replace_the_skeleton_with_the_form_when_the_session_is_read',
      (tester) async {
        // Rule: API-01.
        // Arrange
        final session = Completer<Optional<String>>();
        await tester.pumpWidget(
          MaterialApp(
            home: AccountScreen(
              look: _still,
              presenterFor: (view) => _waitingPresenter(view, session.future),
            ),
          ),
        );

        // Act
        session.complete(const Optional.none());
        await tester.pumpAndSettle();

        // Assert
        expect(
          [
            find.byKey(const Key('skeleton')).evaluate().length,
            find.byKey(const Key('email')).evaluate().length,
          ],
          [0, 1],
        );
      },
    );
  });

  group('AccountButton', () {
    Future<void> openButton(WidgetTester tester, _FakeAccount account) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              actions: [
                AccountButton(
                  color: _still.mutedText,
                  presenterFor: account.presenterFor,
                  open: (_) => AccountScreen(
                    look: _still,
                    presenterFor: account.presenterFor,
                  ),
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
                color: GameTheme.neonArcade.mutedText,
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
