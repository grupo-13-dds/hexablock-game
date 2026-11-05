import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';

import 'ascii_board.dart';
import 'event_text.dart';

/// Plays one Hexa Lines match: reads moves, calls the engine, draws.
///
/// [read] returns the next input line, or null when the input ended.
void playLines(int seed, String? Function() read, StringSink out) {
  const factory = LinesFactory();
  final engine = GameEngine<Color, PlacePiece, LinesState>(
    factory.createRules(),
    factory.createInitialState(seed),
    initial: MenuState<PlacePiece>(),
    history: factory.createHistory(),
  );
  final log = TurnLog();
  engine
    ..subscribe(log)
    ..start();
  log.take();
  out.writeln(
    '\n== Hexa Lines ==\n'
    'Type "<slot> <q> <r>" to put a tray piece with its anchor @ on (q, r); '
    '"q" quits.',
  );
  while (true) {
    _draw(engine.state, out);
    if (engine.matchState.name == 'game over') {
      out.writeln('Final score: ${engine.state.score}');
      return;
    }
    out.write('lines> ');
    final input = read()?.trim();
    if (input == null || input == 'q') return;
    final move = _parse(input);
    if (move == null) {
      out.writeln('Expected "<slot> <q> <r>" with whole numbers, or "q".');
      continue;
    }
    engine.play(move);
    for (final line in log.take()) {
      out.writeln('  - $line');
    }
  }
}

PlacePiece? _parse(String input) {
  final parts = input.split(RegExp(r'\s+')).map(int.tryParse).toList();
  if (parts.length != 3 || parts.contains(null)) return null;
  return PlacePiece(parts[0]!, HexCoord(parts[1]!, parts[2]!));
}

void _draw(LinesState state, StringSink out) {
  out
    ..writeln()
    ..writeln(renderBoard<Color>(state.board, (c) => c.name[0].toUpperCase()))
    ..writeln('Tray (@ = anchor):');
  for (var slot = 0; slot < state.tray.length; slot++) {
    final piece = state.tray[slot];
    if (piece == null) {
      out.writeln('  [$slot] used');
      continue;
    }
    out.writeln('  [$slot] ${piece.fill.name}');
    for (final line in renderFootprint(piece.footprint.cells).split('\n')) {
      out.writeln('      $line');
    }
  }
  out.writeln('Score: ${state.score}  Streak: ${state.streak}');
}
