import 'package:domain/contracts/i_clock.dart';

import '../ports/i_logger.dart';
import '../use_case_decorator.dart';

/// The logging aspect: logs when any use case starts, how it ended (its
/// result, or the kind of error it threw) and how long it took, without the
/// use case containing a single logger call (AOP-01).
///
/// Decorator pattern: a concrete decorator over `UseCaseDecorator`. It
/// implements `IUseCase<TInput, TOutput>` and wraps another one, so `main`
/// can wrap any use case with it (for example `ApplyMoveUseCase`, the
/// assignment's example in §3.5) and the caller cannot tell the difference.
/// The wrapped use case stays closed to modification (OCP) and the aspect
/// has one job (SRP). Since the use cases are generic, one wrapped use case
/// covers every variant.
///
/// It is the one place a use case's run is logged: a wrapper that tolerates
/// a failure (a sync that must not fail a save) catches it silently, since
/// the `LoggedUseCase` around the step that failed already logged it.
///
/// The output is logged as it describes itself (`toString`): each result
/// type gives a short line that holds no secret (`AccessToken` prints
/// `hidden`), so the aspect stays generic and needs no describer per type.
/// The input is never logged, since a request can hold a password. Of an
/// error, only its type is logged, since its text can hold a path or an
/// email. A failure is passed on unchanged; the aspect never hides an
/// error. The time comes from the [IClock] port (hard rule 4).
final class LoggedUseCase<TInput, TOutput>
    extends UseCaseDecorator<TInput, TOutput> {
  /// Wraps [inner], logging through [logger] under [name] and timing each
  /// run with [clock].
  LoggedUseCase(super.inner, this._logger, this._clock, {required String name})
    : _name = name;

  final ILogger _logger;
  final IClock _clock;
  final String _name;

  @override
  Future<TOutput> execute(TInput input) async {
    _logger.log('$_name started');
    final start = _clock.now();
    try {
      final output = await inner.execute(input);
      _logger.log(
        '$_name finished in ${_millisecondsSince(start)} ms: $output',
      );
      return output;
    } catch (error) {
      _logger.log(
        '$_name failed in ${_millisecondsSince(start)} ms: '
        '${error.runtimeType}',
      );
      rethrow;
    }
  }

  int _millisecondsSince(Duration start) =>
      (_clock.now() - start).inMilliseconds;
}
