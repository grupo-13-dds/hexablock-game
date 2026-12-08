import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'game_entrance.dart';
import 'match_title_bar.dart';
import 'neon_floor.dart';

/// The frame every match screen is drawn in, as the approved design's
/// `Lines`, `Merge` and `Fit` boards draw it: the look's neon ground with
/// its [NeonFloor] at the bottom, the [MatchTitleBar] on top and the match
/// in [body] under it, the whole screen entering as [GameEntrance] says.
///
/// Shared by the Lines, Merge and Fit screens, and by the level grid,
/// which the design's `Niveles` board opens the same way; each passes its
/// title and its content, so the frame knows no game. Its back arrow
/// leaves the screen.
final class MatchScaffold extends StatelessWidget {
  /// Creates the frame titled [title] around [body], in [look], with
  /// [titleEnd] at the title's far right.
  const MatchScaffold({
    super.key,
    required this.look,
    required this.title,
    required this.body,
    this.titleEnd = const SizedBox.shrink(),
  });

  /// The colors it is drawn in.
  final GameTheme look;

  /// The game's name.
  final String title;

  /// What shows at the title's far right, or nothing.
  final Widget titleEnd;

  /// The match: its heads-up display, board and tray, with its pop-ups.
  final Widget body;

  @override
  Widget build(BuildContext context) => look.onGround(
    Scaffold(
      backgroundColor: Colors.transparent,
      body: GameEntrance(
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: NeonFloor(look: look),
            ),
            SafeArea(
              child: Column(
                children: [
                  MatchTitleBar(
                    look: look,
                    title: title,
                    end: titleEnd,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
