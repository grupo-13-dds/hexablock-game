// TEMPORARY(cli): see docs/TEMPORARY.md
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/states/victory_state.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';

import 'ascii_board.dart';
import 'event_text.dart';
import 'stopwatch_clock.dart';

/// One key per direction, in the order of `HexCoord.directions`.
const _keys = ['d', 'e', 'w', 'a', 'z', 'x'];
const _names = [
  'east',
  'north-east',
  'north-west',
  'west',
  'south-west',
  'south-east',
];

/// Plays one Hexa Merge match: reads moves, calls the engine, draws.
///
/// A victory or a game over ends the match: both are final (MRG-10). While
/// it runs, "u" undoes the last slide. [read] returns the next
/// input line, or null when the input ended. Tests may pass a ready-built
/// [engine] (not started); otherwise the match is assembled from
/// [MergeFactory] with [seed].
void playMerge(
  int seed,
  String? Function() read,
  StringSink out, {
  GameEngine<MergeTile, SlideMove, MergeState<MergeTile>>? engine,
}) {
  const factory = MergeFactory();
  if (engine == null) {
    // TEMPORARY(cli): see docs/TEMPORARY.md (engine building: moves to the app's composition root)
    final moves = MoveCounter();
    final timer = MatchTimer(StopwatchClock());
    final random = SeededRandom(seed);
    engine = GameEngine<MergeTile, SlideMove, MergeState<MergeTile>>(
      factory.createRules(
        factory.createScoringPolicy(moves, timer),
        moves,
        timer,
        random,
      ),
      factory.createInitialState(random),
      initial: MenuState<MergeTile, SlideMove, MergeState<MergeTile>>(),
      random: random,
      moveCounter: moves,
      timer: timer,
      history: factory.createHistory(),
    );
  }
  final log = TurnLog();
  engine
    ..subscribe(log)
    ..start();
  log.take();
  out
    ..writeln('\n== Hexa Merge ==')
    ..writeln('Slide every tile with one key ("u" undoes, "q" quits):')
    ..writeln('    w  e      w = north-west   e = north-east')
    ..writeln('   a    d     a = west         d = east')
    ..writeln('    z  x      z = south-west   x = south-east');
  while (true) {
    final state = engine.copyState();
    out
      ..writeln()
      ..writeln(
        renderBoard<MergeTile>(
          state.board,
          (t) => '${t.value}',
          minLabelWidth: 4,
        ),
      )
      ..writeln('Score: ${state.score}  Match: ${engine.matchState.name}');
    final match = engine.matchState;
    if (match is VictoryState<MergeTile, SlideMove, MergeState<MergeTile>>) {
      out.writeln('You won! Final score: ${state.score}');
      return;
    }
    if (match is GameOverState<MergeTile, SlideMove, MergeState<MergeTile>>) {
      out.writeln(
        'Game over: no slide changes the board. Final score: ${state.score}',
      );
      return;
    }
    out.write('merge> ');
    final input = read()?.trim().toLowerCase();
    if (input == null || input == 'q') return;
    final key = _keys.indexOf(input);
    if (input == 'u') {
      engine.undo();
    } else if (key >= 0) {
      if (engine.play(SlideMove(HexCoord.directions[key]))) {
        out.writeln('Slid ${_names[key]}.');
      }
    } else {
      out.writeln('Use ${_keys.join(', ')}, u or q.');
      continue;
    }
    for (final line in log.take()) {
      out.writeln('  - $line');
    }
  }
}
