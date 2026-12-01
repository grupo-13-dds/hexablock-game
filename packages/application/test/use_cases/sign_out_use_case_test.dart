import 'package:application/ports/access_token.dart';
import 'package:application/use_cases/current_session.dart';
import 'package:application/use_cases/sign_out_use_case.dart';
import 'package:test/test.dart';

import '../support/fake_player_name_store.dart';
import '../support/fake_token_store.dart';

void main() {
  group('SignOutUseCase', () {
    test('should_forget_the_token_when_the_player_signs_out', () async {
      // Rule: API-01.
      // Arrange
      final tokens = FakeTokenStore.keeping(
        AccessToken('token-for-player-1', DateTime.utc(2026, 12, 4)),
      );
      final signOut = SignOutUseCase(
        tokens,
        FakePlayerNameStore.keeping('ana'),
      );

      // Act
      await signOut.execute(const CurrentSession());

      // Assert
      expect((await tokens.read()).isPresent, isFalse);
    });

    test('should_forget_the_username_when_the_player_signs_out', () async {
      // Rule: API-01.
      // Arrange
      final names = FakePlayerNameStore.keeping('ana');
      final signOut = SignOutUseCase(
        FakeTokenStore.keeping(
          AccessToken('token-for-player-1', DateTime.utc(2026, 12, 4)),
        ),
        names,
      );

      // Act
      await signOut.execute(const CurrentSession());

      // Assert
      expect(names.kept, isEmpty);
    });
  });
}
