import 'package:flutter/painting.dart';

/// Hexa Merge's tile colors, from 2 upward; past the last, they start
/// again.
///
/// Kept apart from `GameTheme` so that a new game adds a file of its own
/// colors and changes no shared look; `main` hands it to the game's screen
/// and to its home tile.
const List<Color> mergePalette = [
  Color(0xFF3DD2FF),
  Color(0xFF3DA8FF),
  Color(0xFF3DFFD0),
  Color(0xFF3DFF8A),
  Color(0xFF9DFF3D),
  Color(0xFFFFE83D),
  Color(0xFFFFC23D),
  Color(0xFFFF9A3D),
  Color(0xFFFF6B3D),
  Color(0xFFFF3D6E),
  Color(0xFFC46BFF),
];
