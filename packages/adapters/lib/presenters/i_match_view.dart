/// A screen that shows one match.
///
/// The presenter's output port: `MatchPresenter` calls [show] after each
/// change, and the screen only draws what it is given. Observer pattern:
/// the observer; the presenter is its subject.
abstract interface class IMatchView<TViewModel> {
  /// Draws [viewModel], replacing what was shown.
  void show(TViewModel viewModel);
}
