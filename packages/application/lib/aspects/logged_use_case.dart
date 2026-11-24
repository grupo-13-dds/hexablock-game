import '../i_use_case.dart';
import '../ports/i_logger.dart';

/// The logging aspect: logs when any use case starts, finishes or fails,
/// without the use case containing a single logger call (AOP-01).
///
/// Decorator pattern: it implements `IUseCase<TInput, TOutput>` and wraps
/// another one, so `main` can wrap any use case with it (for example
/// `ApplyMoveUseCase`, the assignment's example in §3.5) and the caller
/// cannot tell the difference. The wrapped use case stays closed to
/// modification (OCP) and the aspect has one job (SRP). Since the use cases
/// are generic, one wrapped use case covers every variant.
///
/// It logs only the [name] `main` gives it, never the input or the output: a
/// generic aspect knows nothing about what they hold. A failure is logged
/// and passed on unchanged; the aspect never hides an error.
final class LoggedUseCase<TInput, TOutput>
    implements IUseCase<TInput, TOutput> {
  /// Wraps [inner], logging through [logger] under [name].
  LoggedUseCase(this._inner, this._logger, {required String name})
    : _name = name;

  final IUseCase<TInput, TOutput> _inner;
  final ILogger _logger;
  final String _name;

  @override
  Future<TOutput> execute(TInput input) async {
    _logger.log('$_name started');
    try {
      final output = await _inner.execute(input);
      _logger.log('$_name finished');
      return output;
    } catch (error) {
      _logger.log('$_name failed: $error');
      rethrow;
    }
  }
}
