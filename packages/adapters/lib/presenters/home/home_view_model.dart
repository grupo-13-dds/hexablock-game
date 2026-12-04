/// What the home screen shows: which game is in its big card.
///
/// A presentation value: the game by its id's text, so the screen needs no
/// domain type.
final class HomeViewModel {
  /// Creates the view model featuring [featured].
  const HomeViewModel({required this.featured});

  /// The id of the game in the big card.
  final String featured;
}
