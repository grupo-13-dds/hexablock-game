/// One action of the application, such as starting a game or playing a move.
///
/// Every use case implements it (AGENTS.md, hard rule 3), so one decorator
/// can wrap any of them for a cross-cutting concern such as logging
/// (AOP-01). The result is always a [Future]: some use cases will read or
/// write storage or the network, and one signature lets one decorator fit
/// them all. [TInput] is what the caller hands in and [TOutput] what it gets
/// back.
abstract interface class IUseCase<TInput, TOutput> {
  /// Runs the use case on [input] and gives back its output.
  Future<TOutput> execute(TInput input);
}
