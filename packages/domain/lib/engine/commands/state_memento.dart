part of '../game_engine.dart';

/// A saved point of a match: a copy of the game state and the position of
/// the random generator.
///
/// Memento pattern: the memento. The engine is the originator: only it can
/// read the private fields, because this file is part of its library.
/// `MoveCommand` keeps two of them (before and after its move) and the
/// command history keeps the commands: they are the caretakers, and they
/// never look inside. The move count and the time are not here on purpose:
/// undo and redo never change them.
final class StateMemento<TState extends IClonable<TState>> {
  StateMemento._(this._state, this._randomPosition);

  /// A clone of the game state, so later moves can't alter it.
  final TState _state;

  /// Where the engine's generator was at that point.
  final int _randomPosition;
}
