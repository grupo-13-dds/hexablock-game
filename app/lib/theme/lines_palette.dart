import 'package:flutter/painting.dart';

/// Hexa Lines' piece colors, in LIN-03's order: red, orange, yellow, green,
/// blue, purple.
///
/// Kept apart from `GameTheme` so that a new game adds a file of its own
/// colors and changes no shared look; `main` hands it to the game's screen
/// and to its home tile.
const List<Color> linesPalette = [
  Color(0xFFFF3D6E),
  Color(0xFFFF9A3D),
  Color(0xFFFFE83D),
  Color(0xFF3DFF8A),
  Color(0xFF3DD2FF),
  Color(0xFFC46BFF),
];
