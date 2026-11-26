import 'i_match_controls.dart';

/// The controls of a match that can take its moves back: everything
/// [IMatchControls] offers, plus undo and redo.
///
/// Only the screens of games whose match can undo (Merge, Fit) hold it;
/// Lines' screen holds an [IMatchControls], so it has no undo to call
/// (§3.2). Interface Segregation: a screen depends only on the controls its
/// game has.
abstract interface class IUndoControls<TInput>
    implements IMatchControls<TInput> {
  /// Takes the last move back; whether the match accepted it.
  Future<bool> undo();

  /// Plays the move taken back again; whether the match accepted it.
  Future<bool> redo();
}
