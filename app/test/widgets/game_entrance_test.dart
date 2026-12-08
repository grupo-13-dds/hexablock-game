import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/game_entrance.dart';

/// A screen with a board and a tray under it, entering as [GameEntrance]
/// says when [entering], or built settled without it; on a device that
/// [disableAnimations] or not.
Widget _screen({required bool entering, bool disableAnimations = false}) {
  final page = Column(
    children: [
      GameEntrance.board(
        const SizedBox(key: Key('board'), width: 200, height: 200),
      ),
      GameEntrance.rise(
        const SizedBox(key: Key('tray'), width: 300, height: 80),
      ),
    ],
  );
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: entering ? GameEntrance(child: page) : page),
    ),
  );
}

/// Where the board and the tray are drawn on the screen.
List<Rect> _drawn(WidgetTester tester) => [
  tester.getRect(find.byKey(const Key('board'))),
  tester.getRect(find.byKey(const Key('tray'))),
];

void main() {
  group('GameEntrance', () {
    testWidgets('should_show_the_screen_settled_when_animations_are_disabled', (
      tester,
    ) async {
      // Rule: APP-04.
      // Arrange
      await tester.pumpWidget(_screen(entering: false));
      final settled = _drawn(tester);

      // Act
      await tester.pumpWidget(_screen(entering: true, disableAnimations: true));

      // Assert
      expect([_drawn(tester), tester.hasRunningAnimations], [settled, false]);
    });

    testWidgets('should_grow_the_board_and_raise_the_tray_when_it_opens', (
      tester,
    ) async {
      // Rule: APP-04.
      // Arrange
      await tester.pumpWidget(_screen(entering: false));
      final settled = _drawn(tester);

      // Act
      await tester.pumpWidget(_screen(entering: true));
      final opening = _drawn(tester);

      // Assert: the board starts smaller and the tray lower than they end.
      expect(
        [opening[0].width < settled[0].width, opening[1].top > settled[1].top],
        [true, true],
      );
    });

    testWidgets('should_end_settled_when_the_entrance_is_over', (tester) async {
      // Rule: APP-04.
      // Arrange
      await tester.pumpWidget(_screen(entering: false));
      final settled = _drawn(tester);
      await tester.pumpWidget(_screen(entering: true));

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(_drawn(tester), settled);
    });
  });
}
