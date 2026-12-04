import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_player_name_store.dart';
import 'package:application/ports/i_token_store.dart';
import 'package:application/use_cases/current_session.dart';
import 'package:application/use_cases/read_session_use_case.dart';
import 'package:application/use_cases/sign_out_use_case.dart';
import 'package:test/test.dart';

import '../support/fake_player_name_store.dart';
import '../support/fake_token_store.dart';

/// The sign-out over [tokens] and [names], reading the session after it
/// from the same stores, as `main` builds it.
SignOutUseCase _signOutOver(ITokenStore tokens, IPlayerNameStore names) =>
    SignOutUseCase(tokens, names, ReadSessionUseCase(tokens, names));

FakeTokenStore _signedInTokens() => FakeTokenStore.keeping(
  AccessToken('token-for-player-1', DateTime.utc(2026, 12, 4)),
);

void main() {
  group('SignOutUseCase', () {
    test('should_forget_the_token_when_the_player_signs_out', () async {
      // Rule: API-01.
      // Arrange
      final tokens = _signedInTokens();
      final signOut = _signOutOver(tokens, FakePlayerNameStore.keeping('ana'));

      // Act
      await signOut.execute(const CurrentSession());

      // Assert
      expect(await tokens.keptValue(), 'none');
    });

    test('should_forget_the_username_when_the_player_signs_out', () async {
      // Rule: API-01.
      // Arrange
      final names = FakePlayerNameStore.keeping('ana');
      final signOut = _signOutOver(_signedInTokens(), names);

      // Act
      await signOut.execute(const CurrentSession());

      // Assert
      expect(names.kept, isEmpty);
    });

    test('should_give_back_nobody_when_the_player_signs_out', () async {
      // Rule: API-01.
      // Arrange
      final signOut = _signOutOver(
        _signedInTokens(),
        FakePlayerNameStore.keeping('ana'),
      );

      // Act
      final session = await signOut.execute(const CurrentSession());

      // Assert
      expect(
        session.fold(some: (name) => name, none: () => 'nobody'),
        'nobody',
      );
    });
  });
}
