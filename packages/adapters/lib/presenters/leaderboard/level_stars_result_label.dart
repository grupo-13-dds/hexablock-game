import 'package:domain/engine/game_result.dart';

import 'i_result_label.dart';

/// Writes a play of a level-based game ranked by stars and then time (Fit)
/// as both: "3 stars, 0:40".
///
/// Strategy pattern: a concrete strategy of [IResultLabel]. Fit's score is
/// its stars (FIT-14).
final class LevelStarsResultLabel implements IResultLabel {
  /// Creates the label.
  const LevelStarsResultLabel();

  @override
  String labelOf(GameResult best) {
    final seconds = (best.elapsed.inSeconds % 60).toString().padLeft(2, '0');
    final stars = best.score == 1 ? '1 star' : '${best.score} stars';
    return '$stars, ${best.elapsed.inMinutes}:$seconds';
  }
}
