import 'package:flutter/material.dart';

/// The home screen's leaderboard button, which opens the leaderboard screen
/// (API-03).
///
/// `main` gives it the screen already wired, as it gives each `GameEntry`
/// its game's screen.
final class LeaderboardButton extends StatelessWidget {
  /// Creates the button that opens what [open] builds.
  const LeaderboardButton({super.key, required this.open});

  /// Builds the leaderboard screen.
  final WidgetBuilder open;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('leaderboard'),
    icon: const Icon(Icons.leaderboard),
    tooltip: 'Leaderboard',
    onPressed: () =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: open)),
  );
}
