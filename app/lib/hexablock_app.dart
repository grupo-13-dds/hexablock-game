import 'package:adapters/presenters/i_match_view.dart';
import 'package:adapters/presenters/lines/lines_view_model.dart';
import 'package:adapters/presenters/match_presenter.dart';
import 'package:domain/variants/lines/color.dart' as lines;
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:flutter/material.dart';

import 'screens/lines_screen.dart';

/// The HexaBlock Suite app. For now it opens straight on Lines; the game
/// menu comes with the other games.
final class HexaBlockApp extends StatelessWidget {
  /// Creates the app; [startLines] starts each Lines match, as `main`
  /// wired it.
  const HexaBlockApp({super.key, required this.startLines});

  /// Starts a Lines match shown on the view it is given.
  final Future<
    MatchPresenter<lines.Color, PlacePiece, LinesState, LinesViewModel>
  >
  Function(IMatchView<LinesViewModel> view)
  startLines;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'HexaBlock',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: LinesScreen(startMatch: startLines),
  );
}
