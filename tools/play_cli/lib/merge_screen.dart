import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/geometry/hex_coord.dart';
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
/// [read] returns the next input line, or null when the input ended.
void playMerge(int seed, String? Function() read, StringSink out) {
  const factory = MergeFactory();
  final engine = GameEngine<MergeTile, SlideMove, MergeState<MergeTile>>(
    factory.createRules(),
    factory.createInitialState(seed),
    initial: MenuState<SlideMove>(),
    history: factory.createHistory(),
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
    final state = engine.state;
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
    out.write('merge> ');
    final input = read()?.trim().toLowerCase();
    if (input == null || input == 'q') return;
    final key = _keys.indexOf(input);
    if (input == 'u') {
      engine.undo();
    } else if (key >= 0) {
      engine.play(SlideMove(HexCoord.directions[key]));
      out.writeln('Slid ${_names[key]}.');
    } else {
      out.writeln('Use ${_keys.join(', ')}, u or q.');
      continue;
    }
    for (final line in log.take()) {
      out.writeln('  - $line');
    }
  }
}
