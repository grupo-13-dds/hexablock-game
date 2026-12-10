import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/drag_gesture.dart';
import 'package:hexablock/widgets/gesture_help.dart';
import 'package:hexablock/widgets/pointing_hand.dart';
import 'package:hexablock/widgets/swipe_gesture.dart';

final Finder _hand = find.byType(PointingHand);

/// Lays [help] over a stand-in match, a board above a tray, played while
/// [active], on a phone that reduces motion when [reduceMotion].
Future<void> _openMatch(
  WidgetTester tester,
  GestureHelp help, {
  bool active = true,
  bool reduceMotion = false,
}) async {
  final board = GlobalKey();
  final tray = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(
          body: help.over(
            Column(
              children: [
                SizedBox(key: board, width: 300, height: 300),
                SizedBox(key: tray, width: 300, height: 100),
              ],
            ),
            active: active,
            board: board,
            start: tray,
          ),
        ),
      ),
    ),
  );
}

GestureHelp _drag({bool on = true}) => GestureHelp(
  gesture: DragGesture(
    look: GameTheme.neonArcade,
    caption: (_) => 'Drag a piece onto the board',
  ),
  on: ValueNotifier(on),
);

void main() {
  group('GestureHelp', () {
    testWidgets('should_show_the_hand_when_the_match_is_idle_for_the_delay', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openMatch(tester, _drag());

      // Act
      await tester.pump(GestureHelp.defaultIdle);
      await tester.pump(const Duration(milliseconds: 500));

      // Assert
      expect(_hand, findsOneWidget);
    });

    testWidgets('should_not_show_the_hand_when_the_delay_has_not_passed', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openMatch(tester, _drag());

      // Act
      await tester.pump(
        GestureHelp.defaultIdle - const Duration(milliseconds: 100),
      );

      // Assert
      expect(_hand, findsNothing);
    });

    testWidgets('should_hide_the_hand_when_the_player_touches_the_match', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openMatch(tester, _drag());
      await tester.pump(GestureHelp.defaultIdle);
      await tester.pump(const Duration(milliseconds: 500));

      // Act
      await tester.tapAt(const Offset(150, 150));
      await tester.pump();

      // Assert
      expect(_hand, findsNothing);
    });

    testWidgets('should_wait_the_whole_delay_again_when_the_player_touches', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openMatch(tester, _drag());
      await tester.pump(const Duration(seconds: 4));

      // Act
      await tester.tapAt(const Offset(150, 150));
      await tester.pump(const Duration(seconds: 4));

      // Assert
      expect(_hand, findsNothing);
    });

    testWidgets('should_not_show_the_hand_when_a_finger_stays_down', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange: the player holds a piece to think.
      await _openMatch(tester, _drag());
      final finger = await tester.startGesture(const Offset(150, 150));

      // Act
      await tester.pump(GestureHelp.defaultIdle + const Duration(seconds: 2));

      // Assert
      expect(_hand, findsNothing);
      await finger.up();
    });

    testWidgets('should_show_the_hand_when_the_delay_passes_after_a_lift', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openMatch(tester, _drag());
      final finger = await tester.startGesture(const Offset(150, 150));
      await tester.pump(GestureHelp.defaultIdle + const Duration(seconds: 2));

      // Act
      await finger.up();
      await tester.pump(GestureHelp.defaultIdle);
      await tester.pump();

      // Assert
      expect(_hand, findsOneWidget);
    });

    testWidgets('should_hide_the_hand_when_the_gesture_is_over', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final gesture = DragGesture(
        look: GameTheme.neonArcade,
        caption: (_) => 'Drag',
      );
      await _openMatch(
        tester,
        GestureHelp(gesture: gesture, on: ValueNotifier(true)),
      );
      await tester.pump(GestureHelp.defaultIdle);

      // Act
      await tester.pump(gesture.length + const Duration(milliseconds: 100));
      await tester.pump();

      // Assert
      expect(_hand, findsNothing);
    });

    testWidgets('should_not_show_the_hand_when_the_setting_is_off', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openMatch(tester, _drag(on: false));

      // Act
      await tester.pump(GestureHelp.defaultIdle * 2);

      // Assert
      expect(_hand, findsNothing);
    });

    testWidgets('should_hide_the_hand_when_the_setting_is_turned_off', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final on = ValueNotifier(true);
      await _openMatch(
        tester,
        GestureHelp(
          gesture: DragGesture(
            look: GameTheme.neonArcade,
            caption: (_) => 'Drag',
          ),
          on: on,
        ),
      );
      await tester.pump(GestureHelp.defaultIdle);

      // Act
      on.value = false;
      await tester.pump();

      // Assert
      expect(_hand, findsNothing);
    });

    testWidgets('should_not_show_the_hand_when_the_match_is_not_played', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openMatch(tester, _drag(), active: false);

      // Act
      await tester.pump(GestureHelp.defaultIdle * 2);

      // Assert
      expect(_hand, findsNothing);
    });

    testWidgets('should_hold_the_hand_still_when_animations_are_disabled', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openMatch(tester, _drag(), reduceMotion: true);
      await tester.pump(GestureHelp.defaultIdle);
      final first = tester.getTopLeft(_hand);

      // Act
      await tester.pump(const Duration(seconds: 1));

      // Assert
      expect(tester.getTopLeft(_hand), first);
    });

    testWidgets('should_carry_the_hand_toward_the_board_when_it_drags', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openMatch(tester, _drag());
      await tester.pump(GestureHelp.defaultIdle);
      await tester.pump(const Duration(milliseconds: 500));
      final onTray = tester.getTopLeft(_hand);

      // Act
      await tester.pump(const Duration(milliseconds: 1600));

      // Assert
      expect(tester.getTopLeft(_hand).dy, lessThan(onTray.dy));
    });

    testWidgets('should_show_the_swipe_caption_when_the_swipe_help_shows', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openMatch(
        tester,
        GestureHelp(
          gesture: SwipeGesture(
            look: GameTheme.neonArcade,
            caption: (_) => 'Swipe in any of the six directions',
          ),
          on: ValueNotifier(true),
        ),
      );

      // Act
      await tester.pump(GestureHelp.defaultIdle);
      await tester.pump(const Duration(milliseconds: 500));

      // Assert
      expect(find.text('Swipe in any of the six directions'), findsOneWidget);
    });
  });
}
