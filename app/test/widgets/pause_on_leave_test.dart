import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/pause_on_leave.dart';

void main() {
  group('PauseOnLeave', () {
    testWidgets('should_pause_when_the_screen_is_left', (tester) async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      var pauses = 0;
      await tester.pumpWidget(
        PauseOnLeave(onLeave: () => pauses++, child: const SizedBox()),
      );

      // Act
      await tester.pumpWidget(const SizedBox());

      // Assert
      expect(pauses, 1);
    });

    testWidgets('should_pause_when_the_app_is_hidden', (tester) async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      var pauses = 0;
      await tester.pumpWidget(
        PauseOnLeave(onLeave: () => pauses++, child: const SizedBox()),
      );

      // Act
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);

      // Assert
      expect(pauses, 1);
    });

    testWidgets('should_not_pause_when_the_screen_stays', (tester) async {
      // Arrange
      var pauses = 0;

      // Act
      await tester.pumpWidget(
        PauseOnLeave(onLeave: () => pauses++, child: const SizedBox()),
      );

      // Assert
      expect(pauses, 0);
    });
  });
}
