import 'package:flutter/painting.dart';

/// Hexa Fit's piece colors, by piece number; past the last, they start
/// again.
///
/// Kept apart from `GameTheme` so that a new game adds a file of its own
/// colors and changes no shared look; `main` hands it to the game's screen
/// and to its home tile.
const List<Color> fitPalette = [
  Color(0xFF3DFFD0),
  Color(0xFFFF9A3D),
  Color(0xFF6B7BFF),
  Color(0xFFFF3D9A),
  Color(0xFF9DFF3D),
  Color(0xFFFFD23D),
  Color(0xFF3DD2FF),
  Color(0xFFA64DFF),
];
