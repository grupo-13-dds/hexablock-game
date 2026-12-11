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

/// Plays the entrance, the pause and the hand-over, frame by frame, for 4
/// seconds.
Future<void> _handOver(WidgetTester tester) async {
  for (var frame = 0; frame < 80; frame++) {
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

      // Act: past the splash's minimum, which counts on frames too.
      await tester.pumpWidget(_splash(setup.future, disableAnimations: true));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      // Assert
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should_keep_the_minimum_when_animations_are_disabled', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange: the phone's setting, which Flutter's controllers read.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        _splash(Future.value(_app), disableAnimations: true),
      );

      // Act: 2 s, frame by frame.
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      // Assert
      expect(find.text('the app'), findsNothing);

      // Let the minimum end, so nothing is left pending.
      await _handOver(tester);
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
      await tester.pump(const Duration(seconds: 3));

      // Assert
      expect(find.text('the app'), findsOneWidget);
    });

    testWidgets(
      'should_keep_the_splash_when_the_app_is_ready_before_the_pause_ends',
      (tester) async {
        // Rule: APP-01.
        // Arrange
        await tester.pumpWidget(_splash(Future.value(_app)));

        // Act: the entrance (650 ms) has played, the pause has not ended.
        for (var frame = 0; frame < 30; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
        }

        // Assert
        expect(_theSplash, findsOneWidget);
        expect(find.text('the app'), findsNothing);

        // Let the pause end so no timer is left pending.
        await _handOver(tester);
      },
    );

    testWidgets(
      'should_hand_over_at_once_when_the_app_is_ready_after_the_minimum',
      (tester) async {
        // Rule: APP-01.
        // Arrange: a setup slower than the entrance and the pause.
        final setup = Completer<Widget>();
        await tester.pumpWidget(_splash(setup.future));
        await tester.pump(const Duration(seconds: 3));

        // Act
        setup.complete(_app);
        await tester.pump();

        // Assert
        expect(find.text('the app'), findsOneWidget);
      },
    );

    testWidgets('should_keep_the_app_when_the_device_turns_animations_off', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final counts = _FakeCounts();
      final app = _FakeCountedApp(counts);
      await tester.pumpWidget(_splash(Future.value(app)));
      await _handOver(tester);

      // Act: the player turns the phone's animations off and comes back.
      await tester.pumpWidget(
        _splash(Future.value(app), disableAnimations: true),
      );
      await tester.pump();

      // Assert: the app on screen is the same, not built again.
      expect(counts.created, 1);
    });

    testWidgets('should_pass_a_tap_to_the_app_when_the_splash_fades_out', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange: the entrance and the pause have played and the hand-over
      // is under way.
      final counts = _FakeCounts();
      await tester.pumpWidget(_splash(Future.value(_FakeCountedApp(counts))));
      for (var frame = 0; frame < 45; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      // Act
      await tester.tapAt(const Offset(400, 300));

      // Assert
      expect(counts.taps, 1);
    });
  });
}

/// How many times [_FakeCountedApp]'s state was created, and how many taps
/// reached it.
final class _FakeCounts {
  int created = 0;
  int taps = 0;
}

/// An app that counts in [counts].
final class _FakeCountedApp extends StatefulWidget {
  const _FakeCountedApp(this.counts);

  final _FakeCounts counts;

  @override
  State<_FakeCountedApp> createState() => _FakeCountedAppState();
}

final class _FakeCountedAppState extends State<_FakeCountedApp> {
  @override
  void initState() {
    super.initState();
    widget.counts.created++;
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => widget.counts.taps++,
    child: const SizedBox.expand(),
  );
}
