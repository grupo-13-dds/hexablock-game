part of '../game_engine.dart';

/// A saved point of a match: a copy of the game state.
///
/// Memento pattern: the memento. The engine is the originator: only it can
/// read the private field, because this file is part of its library.
/// `MoveCommand` keeps two of them (before and after its move) and the
/// command history keeps the commands: they are the caretakers, and they
/// never look inside. The state holds its piece source and its random
/// generator, so the copy also keeps which pieces come next. The move count
/// and the time are not here on purpose: they are the session's, and undo
/// and redo never change them.
final class StateMemento<TState extends IClonable<TState>> {
  StateMemento._(this._state);

  /// A clone of the game state, so later moves can't alter it.
  final TState _state;
}
