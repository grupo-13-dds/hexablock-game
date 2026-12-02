import 'i_use_case.dart';

/// Wraps a use case to add something around it, forwarding the rest.
///
/// Decorator pattern: the base decorator. It implements [IUseCase] and holds
/// another one, so decorators stack on any use case and its caller cannot
/// tell the difference. A decorator for a cross-cutting concern is an aspect
/// (`LoggedUseCase`, AOP-01); one for an application policy is not
/// (`SaveProgressOnMatchEndUseCase`). Either way the wrapped use case stays closed
/// to modification (OCP).
abstract base class UseCaseDecorator<TInput, TOutput>
    implements IUseCase<TInput, TOutput> {
  /// Wraps [inner].
  UseCaseDecorator(this.inner);

  /// The use case this decorator wraps.
  final IUseCase<TInput, TOutput> inner;

  @override
  Future<TOutput> execute(TInput input) => inner.execute(input);
}
