// TEMPORARY(cli): see docs/TEMPORARY.md
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/shared/i_game_variant_factory.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';

import 'ascii_board.dart';
import 'event_text.dart';
import 'printing_listener_error_sink.dart';
import 'start_match.dart';
import 'stopwatch_clock.dart';

/// One key per direction, in the order of `HexDirection.values`.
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
/// input line, or null when the input ended. The screen builds the engine
/// from [factory] (by default [MergeFactory]) with [seed]; tests pass a fake
/// factory to script a known position.
void playMerge(
  int seed,
  String? Function() read,
  StringSink out, {
  IGameVariantFactory<MergeTile, SlideMove, Object, MergeState<MergeTile>>?
  factory,
}) {
  // TEMPORARY(cli): see docs/TEMPORARY.md (match assembly: moves to StartGameUseCase)
  final engine = startMatch(
    factory ?? const MergeFactory(HexGeometry()),
    random: SeededRandom(seed),
    clock: StopwatchClock(),
    listenerErrors: PrintingListenerErrorSink(out),
  );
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
      ..writeln(
        'Score: ${state.score}  Match: ${switch (engine.phase) {
          MatchPhase.menu => 'menu',
          MatchPhase.playing => 'playing',
          MatchPhase.resolving => 'resolving',
          MatchPhase.paused => 'paused',
          MatchPhase.victory => 'victory',
          MatchPhase.gameOver => 'game over',
        }}',
      );
    if (engine.phase == MatchPhase.victory) {
      out.writeln('You won! Final score: ${state.score}');
      return;
    }
    if (engine.phase == MatchPhase.gameOver) {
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
      if (engine.play(SlideMove(HexDirection.values[key])).accepted) {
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
