import 'leaderboard_view_model.dart';

/// A screen that shows the leaderboards.
///
/// The leaderboard presenter's output port, as `ILevelGridView` is the
/// level grid's: `LeaderboardPresenter` calls [show], and the screen only
/// draws what it is given. Observer pattern: the observer; the presenter is
/// its subject.
abstract interface class ILeaderboardView {
  /// Draws [viewModel], replacing what was shown.
  void show(LeaderboardViewModel viewModel);
}
