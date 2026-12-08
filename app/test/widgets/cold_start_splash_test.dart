import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/cold_start_splash.dart';

/// The splash over the [app] being set up, on a device that
/// [disableAnimations] or not.
Widget _splash(Future<Widget> app, {bool disableAnimations = false}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: ColdStartSplash(look: GameTheme.neonArcade, app: app),
    );

/// An app that only says it is there.
const Widget _app = Directionality(
  textDirection: TextDirection.ltr,
  child: Text('the app'),
);

/// Plays the entrance and the hand-over, frame by frame, for 2 seconds.
Future<void> _handOver(WidgetTester tester) async {
  for (var frame = 0; frame < 40; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

final Finder _theSplash = find.byKey(const Key('splash'));

void main() {
  group('ColdStartSplash', () {
    testWidgets('should_keep_the_splash_when_the_app_is_still_set_up', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final setup = Completer<Widget>();

      // Act
      await tester.pumpWidget(_splash(setup.future));
      await tester.pump(const Duration(seconds: 3));

      // Assert
      expect(_theSplash, findsOneWidget);
    });

    testWidgets('should_show_the_app_when_the_setup_completes', (tester) async {
      // Rule: APP-01.
      // Arrange
      final setup = Completer<Widget>();
      await tester.pumpWidget(_splash(setup.future));

      // Act
      setup.complete(_app);
      await _handOver(tester);

      // Assert
      expect(find.text('the app'), findsOneWidget);
    });

    testWidgets('should_remove_the_splash_when_the_app_has_faded_in', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final setup = Completer<Widget>();
      await tester.pumpWidget(_splash(setup.future));

      // Act
      setup.complete(_app);
      await _handOver(tester);

      // Assert
      expect(_theSplash, findsNothing);
    });

    testWidgets('should_not_show_the_splash_again_when_the_app_resumes', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await tester.pumpWidget(_splash(Future.value(_app)));
      await _handOver(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);

      // Act
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      // Assert
      expect(_theSplash, findsNothing);
    });

    testWidgets('should_loop_while_the_app_loads_when_animations_are_on', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final setup = Completer<Widget>();

      // Act
      await tester.pumpWidget(_splash(setup.future));
      await tester.pump(const Duration(seconds: 2));

      // Assert
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('should_stop_its_loops_when_animations_are_disabled', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final setup = Completer<Widget>();

      // Act
      await tester.pumpWidget(_splash(setup.future, disableAnimations: true));
      await tester.pump();

      // Assert
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should_show_the_app_when_animations_are_disabled', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final setup = Completer<Widget>();
      await tester.pumpWidget(_splash(setup.future, disableAnimations: true));

      // Act
      setup.complete(_app);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Assert
      expect(find.text('the app'), findsOneWidget);
    });
  });
}
