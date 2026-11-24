import 'dart:async';

import 'package:adapters/logging/console_logger.dart';
import 'package:test/test.dart';

void main() {
  group('ConsoleLogger', () {
    test('should_print_the_message_when_logging', () {
      // Arrange
      final printed = <String>[];
      const logger = ConsoleLogger();

      // Act
      runZoned(
        () => logger.log('StartGame started'),
        zoneSpecification: ZoneSpecification(
          print: (_, _, _, line) => printed.add(line),
        ),
      );

      // Assert
      expect(printed, ['[hexablock] StartGame started']);
    });
  });
}
