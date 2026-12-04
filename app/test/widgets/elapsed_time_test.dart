import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/elapsed_time.dart';

/// Shows a clock that starts at [shown] and reads [now] while [running].
Future<void> _openClock(
  WidgetTester tester, {
  required Duration shown,
  required bool running,
  required Duration Function() now,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: ElapsedTime(
        shown: shown,
        running: running,
        read: () async => now(),
      ),
    ),
  ),
);

void main() {
  group('ElapsedTime', () {
    testWidgets('should_show_minutes_and_seconds_when_it_opens', (
      tester,
    ) async {
      // Rule: TST-06.
      // Arrange
      const shown = Duration(seconds: 65);

      // Act
      await _openClock(tester, shown: shown, running: false, now: () => shown);

      // Assert
      expect(find.text('Time: 1:05'), findsOneWidget);
    });

    testWidgets('should_tick_when_the_match_is_being_played', (tester) async {
      // Rule: TST-06.
      // Arrange
      var now = Duration.zero;
      await _openClock(
        tester,
        shown: Duration.zero,
        running: true,
        now: () => now,
      );

      // Act
      now = const Duration(seconds: 7);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      // Assert
      expect(find.text('Time: 0:07'), findsOneWidget);
    });

    testWidgets('should_keep_the_time_when_the_match_is_not_being_played', (
      tester,
    ) async {
      // Rule: TST-06.
      // Arrange
      var now = Duration.zero;
      await _openClock(
        tester,
        shown: Duration.zero,
        running: false,
        now: () => now,
      );

      // Act
      now = const Duration(seconds: 7);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      // Assert
      expect(find.text('Time: 0:00'), findsOneWidget);
    });

    testWidgets('should_keep_the_time_when_it_cannot_be_read', (tester) async {
      // Rule: TST-06.
      // Arrange
      await _openClock(
        tester,
        shown: const Duration(seconds: 3),
        running: true,
        now: () => throw StateError('no match'),
      );

      // Act
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      // Assert
      expect(find.text('Time: 0:03'), findsOneWidget);
    });

    testWidgets('should_start_again_at_zero_when_a_match_is_restarted', (
      tester,
    ) async {
      // Rule: TST-06.
      // Arrange: the clock ticked to 0:20 while the view model shows 0:00.
      await _openClock(
        tester,
        shown: Duration.zero,
        running: true,
        now: () => const Duration(seconds: 20),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      // Act: a restart passes through a phase that is not running.
      await _openClock(
        tester,
        shown: Duration.zero,
        running: false,
        now: () => Duration.zero,
      );
      await _openClock(
        tester,
        shown: Duration.zero,
        running: true,
        now: () => Duration.zero,
      );

      // Assert
      expect(find.text('Time: 0:00'), findsOneWidget);
    });

    testWidgets('should_drop_a_late_read_when_a_new_time_is_shown', (
      tester,
    ) async {
      // Rule: TST-06.
      // Arrange: a read that answers only once a new time is shown.
      final late = Completer<Duration>();
      Widget clock(Duration shown) => MaterialApp(
        home: Scaffold(
          body: ElapsedTime(
            shown: shown,
            running: true,
            read: () => late.future,
          ),
        ),
      );
      await tester.pumpWidget(clock(const Duration(seconds: 41)));
      await tester.pump(const Duration(seconds: 1));

      // Act
      await tester.pumpWidget(clock(const Duration(seconds: 2)));
      late.complete(const Duration(seconds: 41));
      await tester.pump();

      // Assert
      expect(find.text('Time: 0:02'), findsOneWidget);
    });
  });
}
