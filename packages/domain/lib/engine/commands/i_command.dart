/// One action that can be done, taken back and done again.
///
/// Command pattern: the command. Each move is wrapped in one, so a history can
/// keep it, reverse it and repeat it. [TResult] is what doing it produces;
/// the invoker reads it straight from [execute].
abstract interface class ICommand<TResult> {
  /// Does the command's work and gives back what it produced.
  TResult execute();

  /// Takes back what [execute] did.
  void undo();

  /// Does again what [undo] took back, without working it out a second time.
  void redo();
}
