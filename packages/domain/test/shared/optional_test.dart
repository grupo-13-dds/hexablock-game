import 'package:domain/shared/optional.dart';
import 'package:test/test.dart';

void main() {
  group('Optional', () {
    test('should_run_some_with_the_value_when_it_holds_one', () {
      // Arrange
      const optional = Optional.of(7);

      // Act
      final answer = optional.fold(
        some: (value) => 'some $value',
        none: () => 'none',
      );

      // Assert
      expect(answer, 'some 7');
    });

    test('should_run_none_when_it_holds_nothing', () {
      // Arrange
      const optional = Optional<int>.none();

      // Act
      final answer = optional.fold(
        some: (value) => 'some $value',
        none: () => 'none',
      );

      // Assert
      expect(answer, 'none');
    });

    test('should_run_only_one_branch_when_folded', () {
      // Arrange
      const optional = Optional.of('kept');
      final ran = <String>[];

      // Act
      optional.fold(some: (_) => ran.add('some'), none: () => ran.add('none'));

      // Assert
      expect(ran, ['some']);
    });
  });
}
