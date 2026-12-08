import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'neon_hex.dart';

/// A player's avatar, as the design's `Cuenta` and `Ranking` boards draw
/// it: a [NeonHex] in [color] with the first two letters or digits of the
/// player's [username] on it, in capitals.
final class PlayerAvatar extends StatelessWidget {
  /// Creates the avatar of [username], [width] wide, in [color] and
  /// [look].
  const PlayerAvatar({
    super.key,
    required this.username,
    required this.width,
    required this.color,
    required this.look,
  });

  /// The player's name.
  final String username;

  /// How wide the hexagon is.
  final double width;

  /// The hexagon's color.
  final Color color;

  /// The look whose cell style draws it.
  final GameTheme look;

  /// The first two letters or digits of [username], in capitals.
  static String initialsOf(String username) {
    final kept = username.replaceAll(
      RegExp('[^\\p{L}\\p{N}]', unicode: true),
      '',
    );
    return (kept.length > 2 ? kept.substring(0, 2) : kept).toUpperCase();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: NeonHex(
      width: width,
      color: color,
      look: look,
      child: Text(
        initialsOf(username),
        maxLines: 1,
        style: TextStyle(
          fontFamily: GameTheme.displayFont,
          fontVariations: const [FontVariation.weight(600)],
          fontSize: width * 0.32,
          height: 1,
          color: Colors.white,
          shadows: const [
            Shadow(color: Color(0x99000000), offset: Offset(0, 2)),
            Shadow(color: Color(0x73000000), blurRadius: 6),
          ],
        ),
      ),
    ),
  );
}
