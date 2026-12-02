/// What shows a game's best score: the screen of an endless game.
///
/// The port `HighScorePresenter` speaks to, so the adapters name no widget.
abstract interface class IHighScoreView {
  /// Shows [score], the best score kept for the game.
  void showBest(int score);
}
