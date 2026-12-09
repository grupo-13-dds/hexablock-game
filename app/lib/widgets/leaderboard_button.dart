import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'hex_icon_button.dart';

/// The home screen's leaderboard button, a trophy at the top right, which
/// opens the leaderboard screen (API-03).
///
/// `main` gives it the screen already wired, as it gives each `GameEntry`
/// its game's screen.
final class LeaderboardButton extends StatelessWidget {
  /// Creates the button that opens what [open] builds, drawn in [look].
  const LeaderboardButton({
    super.key,
    required this.open,
    this.look = GameTheme.neonArcade,
  });

  /// Builds the leaderboard screen.
  final WidgetBuilder open;

  /// The colors it is drawn in.
  final GameTheme look;

  @override
  Widget build(BuildContext context) => HexIconButton(
    key: const Key('leaderboard'),
    icon: Icon(Icons.emoji_events_outlined, color: look.record),
    tooltip: Texts.of(context).leaderboard,
    look: look,
    onPressed: () =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: open)),
  );
}
