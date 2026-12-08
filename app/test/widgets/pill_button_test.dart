import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/i_pill_icon.dart';
import 'package:hexablock/widgets/pill_button.dart';

/// A mint button saying "Resume", with [icon] beside its label.
Widget _button(IPillIcon icon) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: PillButton(
        label: 'Resume',
        look: GameTheme.neonArcade,
        icon: icon,
        onPressed: () {},
      ),
    ),
  ),
);

void main() {
  group('PillButton', () {
    testWidgets('should_show_the_icon_before_the_label_when_one_is_given', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(
        _button(const IPillIcon.before(Icons.play_arrow_rounded)),
      );

      // Assert
      expect(
        tester.getCenter(find.byIcon(Icons.play_arrow_rounded)).dx <
            tester.getCenter(find.text('Resume')).dx,
        isTrue,
      );
    });

    testWidgets('should_show_no_icon_when_none_is_given', (tester) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_button(IPillIcon.none));

      // Assert
      expect(find.byType(Icon), findsNothing);
    });
  });
}
