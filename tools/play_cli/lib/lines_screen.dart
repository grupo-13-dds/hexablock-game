// TEMPORARY(cli): see docs/TEMPORARY.md
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/shared/i_game_variant_factory.dart';
import 'package:domain/engine/states/match_actions.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';

import 'ascii_board.dart';
import 'event_text.dart';
import 'printing_listener_error_sink.dart';
import 'stopwatch_clock.dart';

/// Plays one Hexa Lines match: reads moves, calls the engine, draws.
///
/// The player types what the board shows: a tray slot, a row and a position
/// in that row, all counted from 1. This screen converts them to the domain's
/// axial coordinates and back; every rule stays in the domain.
///
/// [read] returns the next input line, or null when the input ended. The
/// screen builds the engine from [factory] (by default [LinesFactory]) with
/// [seed]; tests pass a fake factory to script a known position.
void playLines(
  int seed,
  String? Function() read,
  StringSink out, {
  IGameVariantFactory<Color, PlacePiece, Object, LinesState>? factory,
}) {
  // TEMPORARY(cli): see docs/TEMPORARY.md (match assembly: moves to StartGameUseCase)
  factory ??= const LinesFactory();
  final counter = MoveCounter();
  final timer = MatchTimer(StopwatchClock());
  final random = SeededRandom(seed);
  final scoring = factory.createScoringPolicy(counter, timer);
  final engine = GameEngine<Color, PlacePiece, LinesState>(
    factory.createRules(scoring, counter, timer, random),
    factory.createInitialState(random),
    random: random,
    moveCounter: counter,
    timer: timer,
    history: factory.createHistory(),
    listenerErrors: PrintingListenerErrorSink(out),
    initial: const MenuState(),
  );
  final log = TurnLog();
  engine
    ..subscribe(log)
    ..dispatch(const StartMatch());
  log.take();
  out.writeln(
    '\n== Hexa Lines ==\n'
    'Type "<slot> <row> <pos>" to put a tray piece with its anchor @ on that '
    'cell (rows count from the top, positions from the left of the row, all '
    'from 1); "q" quits.',
  );
  while (true) {
    final state = engine.copyState();
    _draw(state, out);
    if (engine.phase == MatchPhase.gameOver) {
      out.writeln('Final score: ${state.score}');
      return;
    }
    out.write('lines> ');
    final input = read()?.trim();
    if (input == null || input == 'q') return;
    final cells = state.board.outline.cells;
    final numbers = _parse(input);
    if (numbers == null) {
      out.writeln('Expected "<slot> <row> <pos>" with whole numbers, or "q".');
      continue;
    }
    final (slot, row, position) = numbers;
    if (slot < 1 || slot > state.tray.length) {
      out.writeln('Slot $slot is not in the tray (1..${state.tray.length}).');
      continue;
    }
    final anchor = coordAt(cells, row, position);
    if (anchor == null) {
      out.writeln('Row $row has no position $position on this board.');
      continue;
    }
    engine.dispatch(PlayMove(PlacePiece(slot - 1, anchor)));
    final anchorText = 'row $row pos $position';
    for (final line in log.take()) {
      out.writeln('  - ${_explain(line, cells, anchorText)}');
    }
  }
}

(int, int, int)? _parse(String input) {
  final parts = input.split(RegExp(r'\s+')).map(int.tryParse).toList();
  if (parts.length != 3 || parts.contains(null)) return null;
  return (parts[0]!, parts[1]!, parts[2]!);
}

// TEMPORARY(cli): see docs/TEMPORARY.md (parses HexCoord out of reason text)
final _coordPattern = RegExp(r'(?:HexCoord)?\((-?\d+), (-?\d+)\)');

/// Rewrites the axial coordinates in an event [line] as rows and positions,
/// and says which cell of the piece a rejection is about.
String _explain(String line, Set<ICoord> cells, String anchorText) {
  String where(HexCoord c) {
    final at = positionOf(cells, c);
    return at == null
        ? 'a cell outside the board'
        : 'row ${at.$1} pos ${at.$2}';
  }

  final text = line
      .replaceAllMapped(_coordPattern, (m) {
        final c = HexCoord(int.parse(m[1]!), int.parse(m[2]!));
        return where(c);
      })
      // The domain counts tray slots from 0; the player counts from 1.
      .replaceAllMapped(
        RegExp(r'(slot|tray piece) (\d+)'),
        (m) => '${m[1]} ${int.parse(m[2]!) + 1}',
      );
  final match = _coordPattern.firstMatch(line);
  if (!line.startsWith('REJECTED:') || match == null) return text;
  final cell = where(HexCoord(int.parse(match[1]!), int.parse(match[2]!)));
  final lead = 'REJECTED: with @ on $anchorText, the piece';
  if (line.endsWith('is already filled')) {
    return '$lead would cover $cell, which is already filled';
  }
  if (line.endsWith('is outside the board')) {
    return '$lead would stick out of the board';
  }
  return text;
}

void _draw(LinesState state, StringSink out) {
  out
    ..writeln()
    ..writeln(renderBoard<Color>(state.board, (c) => c.name[0].toUpperCase()))
    ..writeln('Tray (@ = anchor):');
  for (var slot = 0; slot < state.tray.length; slot++) {
    if (state.usedSlots.contains(slot)) {
      out.writeln('  [${slot + 1}] used');
      continue;
    }
    final piece = state.tray[slot];
    out.writeln('  [${slot + 1}] ${piece.fill.name}');
    for (final line in renderFootprint(piece.footprint.cells).split('\n')) {
      out.writeln('      $line');
    }
  }
  out.writeln('Score: ${state.score}  Streak: ${state.streak}');
}
