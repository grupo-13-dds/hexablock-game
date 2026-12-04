import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'dart:convert';

import 'package:adapters/mappers/lines_saved_match_json_mapper.dart';
import 'package:adapters/mappers/merge_saved_match_json_mapper.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/saved_match_converter.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';

/// Lines' session, the type of its active-match slot.
typedef LinesSession =
    GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>;

/// Merge's session, the type of its active-match slot.
typedef MergeSession =
    UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>;

/// A clock whose time a test sets by hand.
final class FakeClock implements IClock {
  Duration time = Duration.zero;

  @override
  Duration now() => time;
}

const geometry = HexGeometry();
const linesFactory = LinesFactory(geometry);
const mergeFactory = MergeFactory(geometry);

final linesMapper = LinesSavedMatchJsonMapper(linesFactory, geometry);
final mergeMapper = MergeSavedMatchJsonMapper(mergeFactory, geometry);

/// A started Lines match dealt from [seed], timed by [clock].
LinesSession startedLines(IClock clock, {int seed = 7}) {
  final counter = MoveCounter();
  final timer = MatchTimer(clock);
  final scoring = linesFactory.createScoringPolicy(counter, timer);
  return linesFactory.createSession(
    GameEngine<PieceColor, PlacePiece, LinesState, ILinesEvent>(
      linesFactory.createRules(scoring, counter, timer),
      linesFactory.createInitialState(
        linesFactory.createBoardBuilder().build(),
        linesFactory.createPieceSource(),
        seed,
      ),
    ),
    MenuState<PieceColor, PlacePiece, LinesState>(),
    moveCounter: counter,
    timer: timer,
  )..start();
}

/// A started Merge match dealt from [seed], timed by [clock].
MergeSession startedMerge(IClock clock, {int seed = 7}) {
  final counter = MoveCounter();
  final timer = MatchTimer(clock);
  final scoring = mergeFactory.createScoringPolicy(counter, timer);
  return mergeFactory.createSession(
    GameEngine<MergeTile, SlideMove, MergeState, IMergeEvent>(
      mergeFactory.createRules(scoring, counter, timer),
      mergeFactory.createInitialState(
        mergeFactory.createBoardBuilder().build(),
        mergeFactory.createPieceSource(),
        seed,
      ),
    ),
    MenuState<MergeTile, SlideMove, MergeState>(),
    moveCounter: counter,
    timer: timer,
  )..start();
}

/// Lines' converter: Lines has no undo, so each match's history is an empty
/// one, as `main` gives it.
SavedMatchConverter<
  PieceColor,
  PlacePiece,
  Piece<PieceColor>,
  LinesState,
  ILinesEvent,
  LinesSession
>
linesConverter(IClock clock) => SavedMatchConverter(
  linesFactory,
  clock,
  (_) =>
      CommandHistory<
        MoveCommand<PieceColor, PlacePiece, LinesState, ILinesEvent>
      >(),
);

/// Merge's converter, reaching each match's history through the session.
SavedMatchConverter<
  MergeTile,
  SlideMove,
  MergeTile,
  MergeState,
  IMergeEvent,
  MergeSession
>
mergeConverter(IClock clock) =>
    SavedMatchConverter(mergeFactory, clock, (session) => session.history);

/// The first move the Lines match accepts, looking slot by slot and cell
/// by cell; whether one was found.
bool playFirstLinesMove(LinesSession match) {
  for (var slot = 0; slot < 3; slot++) {
    for (final cell in match.copyState().board.outline.cells) {
      if (match.play(PlacePiece(slot, cell)).accepted) return true;
    }
  }
  return false;
}

/// The first slide the Merge match accepts, direction by direction;
/// whether one was found.
bool playFirstMergeMove(MergeSession match, {int from = 0}) {
  final directions = geometry.directions;
  for (var i = 0; i < directions.length; i++) {
    final direction = directions[(from + i) % directions.length];
    if (match.play(SlideMove(direction)).accepted) return true;
  }
  return false;
}

/// [state] as Lines' saved JSON text, for comparing states.
String linesJson(LinesState state) =>
    jsonEncode(linesMapper.stateToJson(state));

/// [state] as Merge's saved JSON text, for comparing states.
String mergeJson(MergeState state) =>
    jsonEncode(mergeMapper.stateToJson(state));
