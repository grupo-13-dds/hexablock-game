/// One action that can be done, taken back and done again.
///
/// Command pattern: the command. Each move is wrapped in one, so a history can
/// keep it, reverse it and repeat it.
abstract interface class ICommand {
  /// Does the action; returns whether it took effect.
  bool execute();

  /// Takes back what [execute] did.
  void undo();

  /// Does again what [undo] took back, without working it out a second time.
  void redo();
}
