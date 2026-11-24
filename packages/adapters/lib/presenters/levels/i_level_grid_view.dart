import 'level_grid_view_model.dart';

/// A screen that shows the levels of one game.
///
/// The level grid presenter's output port, as `IMatchView` is a match's:
/// `LevelGridPresenter` calls [show], and the screen only draws what it is
/// given. Observer pattern: the observer; the presenter is its subject.
abstract interface class ILevelGridView {
  /// Draws [viewModel], replacing what was shown.
  void show(LevelGridViewModel viewModel);
}
