import 'remote_failure.dart';

/// The outcome of one call to a remote service: the [TValue] it answered,
/// or the [RemoteFailure] that kept it from answering.
///
/// Remote ports answer with it instead of throwing for the failures a
/// player meets every day (offline, an expired token, a wrong password), so
/// a failure is a value a use case passes on, never a crash, and no null
/// stands for "failed" (AGENTS.md, rule 7). Its two cases are private
/// implementations of one interface, like `ActionResult`'s endings, and
/// [fold] asks the result itself which case it is, so no caller checks its
/// type.
final class RemoteResult<TValue> {
  /// A call that answered [value].
  RemoteResult.success(TValue value) : _outcome = _Succeeded(value);

  /// A call that failed with [failure].
  RemoteResult.failure(RemoteFailure failure) : _outcome = _Failed(failure);

  final _Outcome<TValue> _outcome;

  /// Whether the call answered.
  bool get succeeded => _outcome.succeeded;

  /// Runs [onSuccess] with the value when the call answered, [onFailure]
  /// with the failure otherwise, and gives back what it returned.
  TOutput fold<TOutput>({
    required TOutput Function(TValue value) onSuccess,
    required TOutput Function(RemoteFailure failure) onFailure,
  }) => _outcome.fold(onSuccess, onFailure);

  @override
  String toString() => _outcome.toString();
}

/// One of the two cases of a [RemoteResult].
abstract interface class _Outcome<TValue> {
  bool get succeeded;

  TOutput fold<TOutput>(
    TOutput Function(TValue value) onSuccess,
    TOutput Function(RemoteFailure failure) onFailure,
  );
}

/// The call answered [_value].
final class _Succeeded<TValue> implements _Outcome<TValue> {
  const _Succeeded(this._value);

  final TValue _value;

  @override
  bool get succeeded => true;

  @override
  TOutput fold<TOutput>(
    TOutput Function(TValue value) onSuccess,
    TOutput Function(RemoteFailure failure) onFailure,
  ) => onSuccess(_value);

  @override
  String toString() => 'RemoteResult.success($_value)';
}

/// The call failed with [_failure].
final class _Failed<TValue> implements _Outcome<TValue> {
  const _Failed(this._failure);

  final RemoteFailure _failure;

  @override
  bool get succeeded => false;

  @override
  TOutput fold<TOutput>(
    TOutput Function(TValue value) onSuccess,
    TOutput Function(RemoteFailure failure) onFailure,
  ) => onFailure(_failure);

  @override
  String toString() => 'RemoteResult.failure($_failure)';
}
