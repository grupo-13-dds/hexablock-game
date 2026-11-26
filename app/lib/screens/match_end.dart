import 'package:domain/engine/states/match_phase.dart';
import 'package:flutter/material.dart';

/// Opens the screen that ends a match when [phase] ends it: what [victory]
/// builds for a won match, what [defeat] builds for a lost one (APP-07).
/// Any other phase opens nothing.
///
/// Every match screen calls it when its match's phase changes, so the
/// choice between victory and defeat is made in one place, by phase and
/// never by game.
void openMatchEnd(
  BuildContext context,
  MatchPhase phase, {
  required WidgetBuilder victory,
  required WidgetBuilder defeat,
}) {
  final WidgetBuilder end;
  switch (phase) {
    case MatchPhase.victory:
      end = victory;
    case MatchPhase.gameOver:
      end = defeat;
    case MatchPhase.menu ||
        MatchPhase.playing ||
        MatchPhase.paused ||
        MatchPhase.resolving:
      return;
  }
  Navigator.of(context).push(MaterialPageRoute<void>(builder: end));
}
