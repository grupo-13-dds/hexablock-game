import 'i_board_motion.dart';

/// A screen that shows one match.
///
/// The presenter's output port: after each change `MatchPresenter` has the
/// screen [play] each step of what happened, then calls [show], and the
/// screen only draws what it is given. Observer pattern: the observer; the
/// presenter is its subject.
abstract interface class IMatchView<TViewModel> {
  /// Draws [viewModel], replacing what was shown.
  void show(TViewModel viewModel);

  /// Animates [motion] on the board as it is shown now; completes when the
  /// motion is over.
  Future<void> play(IBoardMotion motion);

  /// Whether the screen is still open: a match whose screen closed while
  /// it was opening starts no music over the screen below.
  bool get isOpen;
}
