import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/engine/game_engine.dart';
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
/// A victory ends the match. A game over lets the player undo the last move
/// (the domain allows undoing out of a loss) or quit. [read] returns the next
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
    final history = factory.createHistory();
    const time = _NoTime();
    final random = SeededRandom(seed);
    engine = GameEngine<MergeTile, SlideMove, MergeState<MergeTile>>(
      factory.createRules(
        factory.createScoringPolicy(history, time),
        history,
        time,
        random,
      ),
      factory.createInitialState(random),
      initial: MenuState<MergeTile, SlideMove, MergeState<MergeTile>>(),
      random: random,
      history: history,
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
    final over =
        match is GameOverState<MergeTile, SlideMove, MergeState<MergeTile>>;
    if (over) {
      out.writeln(
        'Game over: no slide changes the board. "u" undoes, "q" quits.',
      );
    }
    out.write('merge> ');
    final input = read()?.trim().toLowerCase();
    if (input == null || input == 'q') return;
    final key = _keys.indexOf(input);
    if (input == 'u') {
      engine.undo();
    } else if (key >= 0 && !over) {
      if (engine.play(SlideMove(HexCoord.directions[key]))) {
        out.writeln('Slid ${_names[key]}.');
      }
    } else {
      out.writeln(over ? 'Use u or q.' : 'Use ${_keys.join(', ')}, u or q.');
      continue;
    }
    for (final line in log.take()) {
      out.writeln('  - $line');
    }
  }
}

// Temporary until the engine owns the timer (section A).
final class _NoTime implements ITimed {
  const _NoTime();

  @override
  Duration get elapsed => Duration.zero;
}
