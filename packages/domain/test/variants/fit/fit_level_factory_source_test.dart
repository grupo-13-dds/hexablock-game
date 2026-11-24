import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/fit_level_factory_source.dart';
import 'package:test/test.dart';

import 'fit_test_support.dart';

void main() {
  group('FitLevelFactorySource', () {
    test('should_make_a_factory_of_that_level_when_given_a_level', () {
      // Rule: FIT-01.
      // Arrange
      const source = FitLevelFactorySource(HexGeometry());
      final first = smallLevel();
      final second = smallLevel(figure: '. .');

      // Act
      final firstFactory = source.forLevel(first);
      final secondFactory = source.forLevel(second);

      // Assert: one new factory per level, each on the source's grid.
      expect(identical(firstFactory.level, first), isTrue);
      expect(identical(secondFactory.level, second), isTrue);
      expect(identical(firstFactory, secondFactory), isFalse);
      expect(firstFactory.geometry, const HexGeometry());
    });
  });
}
