/// One action that can be done and taken back.
///
/// Command pattern: the command. Each move is wrapped in one, so a history can
/// keep it and reverse it.
abstract interface class ICommand {
  /// Does the action; returns whether it took effect.
  bool execute();

  /// Takes back what [execute] did.
  void undo();
}
