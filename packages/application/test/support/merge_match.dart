import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/saved_match_converter.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';

/// A Merge match's session, the type of Merge's active-match slot.
typedef MergeSession =
    UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>;

/// A clock whose time a test sets by hand.
final class FakeClock implements IClock {
  Duration time = Duration.zero;

  @override
  Duration now() => time;
}

const _merge = MergeFactory(HexGeometry());

/// A Merge match dealt from [seed], assembled from the factory's products
/// as the start use case does, but in the match state [initial].
MergeSession mergeMatchIn(
  IMatchState<MergeTile, SlideMove, MergeState> initial, {
  int seed = 3,
  IClock? clock,
}) {
  final counter = MoveCounter();
  final timer = MatchTimer(clock ?? FakeClock());
  final scoring = _merge.createScoringPolicy(counter, timer);
  return _merge.createSession(
    GameEngine<MergeTile, SlideMove, MergeState, IMergeEvent>(
      _merge.createRules(scoring, counter, timer),
      _merge.createInitialState(
        _merge.createBoardBuilder().build(),
        _merge.createPieceSource(),
        seed,
      ),
    ),
    initial,
    moveCounter: counter,
    timer: timer,
  );
}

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
    SavedMatchConverter(_merge, clock, (session) => session.history);
