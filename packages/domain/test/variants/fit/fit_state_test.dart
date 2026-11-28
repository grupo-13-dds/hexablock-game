import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:test/test.dart';

import '../../support/match_support.dart';
import 'fit_test_support.dart';

void main() {
  group('FitState', () {
    test('should_refuse_the_points_when_they_are_negative', () {
      // Rule: FIT-14.
      // Arrange
      final state = initialStateOf(
        FitFactory(smallLevel(), const HexGeometry()),
        1,
      );

      // Act
      void add() => state.addPoints(-1);

      // Assert
      expect(add, throwsArgumentError);
    });
  });
}
