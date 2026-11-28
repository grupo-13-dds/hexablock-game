import 'package:domain/engine/game_result.dart';

import 'i_result_label.dart';

/// Writes a play of a game ranked by its high score (Lines, Merge) as its
/// points: "900 points".
///
/// Strategy pattern: a concrete strategy of [IResultLabel].
final class HighScoreResultLabel implements IResultLabel {
  /// Creates the label.
  const HighScoreResultLabel();

  @override
  String labelOf(GameResult best) => '${best.score} points';
}
