import 'package:application/ports/access_token.dart';
import 'package:application/use_cases/current_session.dart';
import 'package:application/use_cases/read_session_use_case.dart';
import 'package:test/test.dart';

import '../support/fake_player_name_store.dart';
import '../support/fake_token_store.dart';

final _token = AccessToken('token-for-player-1', DateTime.utc(2026, 12, 4));

/// The username [session] names, or an empty text when nobody is signed in.
Future<String> _nameIn(ReadSessionUseCase session) async =>
    (await session.execute(
      const CurrentSession(),
    )).fold(some: (name) => name, none: () => '');

void main() {
  group('ReadSessionUseCase', () {
    test('should_name_the_player_when_a_token_and_a_name_are_kept', () async {
      // Rule: API-01.
      // Arrange
      final session = ReadSessionUseCase(
        FakeTokenStore.keeping(_token),
        FakePlayerNameStore.keeping('ana'),
      );

      // Act
      final name = await _nameIn(session);

      // Assert
      expect(name, 'ana');
    });

    test('should_name_nobody_when_no_token_is_kept', () async {
      // Rule: API-01.
      // Arrange
      final session = ReadSessionUseCase(
        FakeTokenStore(),
        FakePlayerNameStore.keeping('ana'),
      );

      // Act
      final name = await _nameIn(session);

      // Assert
      expect(name, isEmpty);
    });

    test('should_name_nobody_when_a_token_is_kept_without_a_name', () async {
      // Rule: API-01.
      // Arrange
      final session = ReadSessionUseCase(
        FakeTokenStore.keeping(_token),
        FakePlayerNameStore(),
      );

      // Act
      final name = await _nameIn(session);

      // Assert
      expect(name, isEmpty);
    });
  });
}
