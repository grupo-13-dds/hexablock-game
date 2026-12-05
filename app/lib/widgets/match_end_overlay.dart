import 'package:adapters/presenters/phase_view.dart';
import 'package:flutter/material.dart';

/// What a match shows over its board when [phase] ends it: what [victory]
/// builds for a won match, what [defeat] builds for a lost one (APP-07).
/// Any other phase shows nothing, and lets every touch reach the match.
///
/// Every match screen puts it over its board, so the choice between
/// victory and defeat is made in one place, by phase and never by game.
/// It follows the phase: a new match, playing, hides it, and a kept match
/// that reopens lost shows it again.
final class MatchEndOverlay extends StatelessWidget {
  /// Creates the overlay for a match in [phase].
  const MatchEndOverlay({
    super.key,
    required this.phase,
    required this.victory,
    required this.defeat,
  });

  /// Where the match is.
  final PhaseView phase;

  /// Builds the pop-up of a won match.
  final WidgetBuilder victory;

  /// Builds the pop-up of a lost match.
  final WidgetBuilder defeat;

  @override
  Widget build(BuildContext context) => switch (phase) {
    PhaseView.won => victory(context),
    PhaseView.lost => defeat(context),
    PhaseView.busy ||
    PhaseView.playing ||
    PhaseView.paused => const SizedBox.shrink(),
  };
}
