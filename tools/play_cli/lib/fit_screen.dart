// TEMPORARY(cli): see docs/TEMPORARY.md
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:domain/engine/states/pause_match.dart';
import 'package:domain/engine/states/play_move.dart';
import 'package:domain/engine/states/redo_move.dart';
import 'package:domain/engine/states/resume_match.dart';
import 'package:domain/engine/states/start_match.dart';
import 'package:domain/engine/states/undo_move.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';

import 'ascii_board.dart';
import 'event_text.dart';
import 'fit_levels.dart';
import 'stopwatch_clock.dart';

/// Plays one Hexa Fit level: asks which level, reads moves, calls the engine,
/// draws.
///
/// Turning a piece is not a move (FIT-06, FIT-10): this screen keeps how far
/// each tray piece is turned and sends the turn with the placement. Every rule
/// stays in the domain. [read] returns the next input line, or null when the
/// input ended. Tests may pass a [clock] to control the playing time;
/// otherwise a [StopwatchClock] gives real time.
void playFit(String? Function() read, StringSink out, {IClock? clock}) {
  final levels = sampleFitLevels();
  out.write('\n== Hexa Fit ==\nChoose a level (1..${levels.length}): ');
  final choice = int.tryParse(read()?.trim() ?? '');
  if (choice == null || choice < 1 || choice > levels.length) {
    out.writeln('No such level.');
    return;
  }
  final level = levels[choice - 1];
  // TEMPORARY(cli): see docs/TEMPORARY.md (match assembly: moves to StartGameUseCase)
  // Fit draws nothing, so any seed deals the same level.
  final factory = FitFactory(level);
  final counter = MoveCounter();
  final timer = MatchTimer(clock ?? StopwatchClock());
  final random = SeededRandom(0);
  final scoring = factory.createScoringPolicy(counter, timer);
  final engine = GameEngine<PieceId, FitPlacement, FitState>(
    factory.createRules(scoring, counter, timer, random),
    factory.createInitialState(random),
    random: random,
    moveCounter: counter,
    timer: timer,
    history: factory.createHistory(),
  );
  final log = TurnLog();
  engine
    ..subscribe(log)
    ..dispatch(const StartMatch());
  log.take();
  out.writeln(
    'Fill the figure with every piece. "<slot> <row> <pos>" places a tray '
    'piece with its anchor @ on that cell (all counted from 1); "l <slot>" '
    'and "r <slot>" turn it 60° left or right first (not a move); "u" undoes, '
    '"y" redoes, "p" pauses or resumes, "q" quits.',
  );
  final turns = <int>[0, 0, 0];
  while (true) {
    final state = engine.copyState();
    final paused = engine.phase == MatchPhase.paused;
    // Read the time once per screen, so every line shows the same value.
    final elapsed = engine.elapsed;
    _draw(state, turns, out);
    out.writeln(
      'Moves: ${engine.moves} (minimum ${level.minimumMoves})  '
      'Time: ${_seconds(elapsed)}${paused ? ' (paused)' : ''}',
    );
    if (engine.phase == MatchPhase.victory) {
      out.writeln(
        'Solved! ${'*' * state.score} (${state.score} of 3 stars) '
        'in ${engine.moves} moves and ${_seconds(elapsed)}.',
      );
      return;
    }
    out.write('fit> ');
    final input = read()?.trim().toLowerCase();
    if (input == null || input == 'q') return;
    final parts = input.split(RegExp(r'\s+'));
    switch (parts) {
      // The tray may change, so turns are forgotten, but only when the undo
      // or redo happened.
      case ['u']:
        if (engine.dispatch(const UndoMove()).accepted) {
          turns.fillRange(0, turns.length, 0);
        }
      case ['y']:
        if (engine.dispatch(const RedoMove()).accepted) {
          turns.fillRange(0, turns.length, 0);
        }
      case ['p']:
        engine.dispatch(paused ? const ResumeMatch() : const PauseMatch());
      case [final side, final slotText] when side == 'l' || side == 'r':
        final slot = _slot(slotText, state, out);
        if (slot == null) continue;
        turns[slot] += side == 'l' ? 1 : -1;
        continue;
      case [final s, final rowText, final posText]:
        final slot = _slot(s, state, out);
        final row = int.tryParse(rowText);
        final position = int.tryParse(posText);
        if (slot == null) continue;
        final cells = state.board.outline.cells;
        final anchor = row == null || position == null
            ? null
            : coordAt(cells, row, position);
        if (anchor == null) {
          out.writeln('There is no row $rowText pos $posText on this figure.');
          continue;
        }
        final placement = FitPlacement(slot, anchor, rotation: turns[slot]);
        if (engine.dispatch(PlayMove(placement)).accepted) {
          turns[slot] = 0;
        }
      default:
        out.writeln(
          'Use "<slot> <row> <pos>", "l <slot>", "r <slot>", u, y, p or q.',
        );
        continue;
    }
    final cells = state.board.outline.cells;
    for (final line in log.take()) {
      out.writeln('  - ${_explain(line, cells)}');
    }
  }
}

/// The 0-based slot for the player's 1-based [text], or null after saying
/// why it is not a tray slot holding a piece.
int? _slot(String text, FitState state, StringSink out) {
  final slot = int.tryParse(text);
  if (slot == null || slot < 1 || slot > state.tray.length) {
    out.writeln('Slot $text is not in the tray (1..${state.tray.length}).');
    return null;
  }
  if (state.tray[slot - 1] == null) {
    out.writeln('Slot $slot is empty.');
    return null;
  }
  return slot - 1;
}

// TEMPORARY(cli): see docs/TEMPORARY.md (parses HexCoord out of reason text)
final _coordPattern = RegExp(r'(?:HexCoord)?\((-?\d+), (-?\d+)\)');

/// Rewrites axial coordinates in an event [line] as rows and positions, and
/// tray slots from the domain's 0-based numbers to the player's 1-based ones.
String _explain(String line, Set<HexCoord> cells) {
  if (line.startsWith('REJECTED:') && line.endsWith('is outside the board')) {
    return 'REJECTED: the piece would stick out of the figure';
  }
  return _readable(line, cells);
}

String _readable(String line, Set<HexCoord> cells) => line
    .replaceAllMapped(_coordPattern, (m) {
      final at = positionOf(
        cells,
        HexCoord(int.parse(m[1]!), int.parse(m[2]!)),
      );
      return at == null
          ? 'a cell outside the figure'
          : 'row ${at.$1} pos ${at.$2}';
    })
    .replaceAllMapped(
      RegExp(r'(slot|tray piece) (\d+)'),
      (m) => '${m[1]} ${int.parse(m[2]!) + 1}',
    );

void _draw(FitState state, List<int> turns, StringSink out) {
  out
    ..writeln()
    ..writeln(renderBoard<PieceId>(state.board, _letter))
    ..writeln('Tray (@ = anchor):');
  for (var slot = 0; slot < state.tray.length; slot++) {
    final piece = state.tray[slot];
    if (piece == null) {
      out.writeln('  [${slot + 1}] empty');
      continue;
    }
    final turned = turns[slot] == 0 ? piece : piece.rotated(turns[slot]);
    out.writeln('  [${slot + 1}] piece ${_letter(piece.fill)}');
    for (final line in renderFootprint(turned.footprint.cells).split('\n')) {
      out.writeln('      $line');
    }
  }
}

/// Pieces are drawn as letters: A for the level's first piece, B for the
/// second, and so on.
String _letter(PieceId id) => String.fromCharCode(65 + id.value);

String _seconds(Duration elapsed) =>
    '${(elapsed.inMilliseconds / 1000).toStringAsFixed(1)} s';
