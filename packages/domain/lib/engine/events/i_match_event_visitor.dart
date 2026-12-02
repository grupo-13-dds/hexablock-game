import 'match_lost.dart';
import 'match_paused.dart';
import 'match_resumed.dart';
import 'match_started.dart';
import 'match_won.dart';
import 'move_rejected.dart';
import 'state_restored.dart';

/// One reaction per kind of match event.
///
/// Visitor pattern: the visitor. An observer of the match channel (the
/// match's sounds, for example) implements it, and each event picks its
/// method through `IMatchEvent.accept`.
abstract interface class IMatchEventVisitor {
  /// Reacts to the match leaving the menu.
  void visitStarted(MatchStarted event);

  /// Reacts to the match being paused.
  void visitPaused(MatchPaused event);

  /// Reacts to the match going on after a pause.
  void visitResumed(MatchResumed event);

  /// Reacts to a refused request.
  void visitRejected(MoveRejected event);

  /// Reacts to a move undone or redone.
  void visitRestored(StateRestored event);

  /// Reacts to the match being won.
  void visitWon(MatchWon event);

  /// Reacts to the match being lost.
  void visitLost(MatchLost event);
}
