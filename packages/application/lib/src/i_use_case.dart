/// One action of the application, such as starting a game or playing a move.
///
/// Every use case implements it (AGENTS.md, hard rule 3), so a single
/// decorator can wrap any of them: see `LoggingUseCaseDecorator`. The result
/// is always a [Future] because some use cases read or write storage or the
/// network, and one signature lets one decorator fit them all.
abstract interface class IUseCase<TInput, TOutput> {
  /// Runs the use case on [input] and returns its output.
  Future<TOutput> execute(TInput input);
}
