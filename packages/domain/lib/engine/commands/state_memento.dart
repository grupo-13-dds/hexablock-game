import '../../contracts/i_clonable.dart';

/// A saved copy of a game state.
///
/// Memento pattern: the memento. It holds a clone made when it was created, so
/// later changes to the live state never reach it.
final class StateMemento<TState extends IClonable<TState>> {
  /// Saves a clone of [state].
  StateMemento(TState state) : _saved = state.clone();

  final TState _saved;

  /// Returns a fresh copy of the saved state, so the memento can be used again.
  TState restore() => _saved.clone();
}
