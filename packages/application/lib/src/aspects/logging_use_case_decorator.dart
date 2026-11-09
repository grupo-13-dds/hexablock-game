import 'package:domain/contracts/i_clock.dart';

import '../i_use_case.dart';
import '../ports/i_logger.dart';

/// The logging aspect (AOP, §3.5): logs the input, the output and the
/// duration of any use case, so no use case calls a logger itself.
///
/// Decorator pattern: the concrete decorator. It implements [IUseCase] and
/// wraps another one, so `main` can put it around every use case of every
/// variant without changing them (OCP).
final class LoggingUseCaseDecorator<TInput, TOutput>
    implements IUseCase<TInput, TOutput> {
  /// Wraps [inner], logging to [logger] under [name] and timing with [clock].
  const LoggingUseCaseDecorator(
    this._inner, {
    required ILogger logger,
    required IClock clock,
    required String name,
  }) : _logger = logger,
       _clock = clock,
       _name = name;

  final IUseCase<TInput, TOutput> _inner;
  final ILogger _logger;
  final IClock _clock;
  final String _name;

  /// Runs the wrapped use case. A failure is logged and reaches the caller
  /// unchanged.
  @override
  Future<TOutput> execute(TInput input) async {
    _logger.info('$_name <- $input');
    final started = _clock.now();
    try {
      final output = await _inner.execute(input);
      _logger.info('$_name -> $output (${_millis(started)} ms)');
      return output;
    } catch (error) {
      _logger.error('$_name failed (${_millis(started)} ms)', error);
      rethrow;
    }
  }

  int _millis(Duration started) => (_clock.now() - started).inMilliseconds;
}
