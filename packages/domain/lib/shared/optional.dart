/// A value that may be missing: one [T], or nothing.
///
/// It is how the code says "maybe nothing" without a nullable (AGENTS.md,
/// rule 7). It has no `isPresent` and no `value` on purpose: those would be
/// a nullable under another name, and reading the value of an empty one
/// would fail. A caller hands [fold] what to do in each case instead, and
/// the optional runs the one that applies, so nobody asks whether a value
/// is there.
///
/// Null Object pattern: the empty optional is a private Null Object that
/// always takes the `none` branch. Use a Null Object of its own instead
/// when the absence has behavior (`NoRandom` draws zeros); use this when it
/// is only absence (a match not held yet, a move not played yet, nothing
/// saved).
abstract interface class Optional<T> {
  /// An optional holding [value].
  const factory Optional.of(T value) = _Some<T>;

  /// An optional holding nothing.
  const factory Optional.none() = _None<T>;

  /// Gives back what [some] returns for the value when there is one, or
  /// what [none] returns otherwise. Only one of the two runs.
  TResult fold<TResult>({
    required TResult Function(T value) some,
    required TResult Function() none,
  });
}

/// The optional that holds a value.
final class _Some<T> implements Optional<T> {
  const _Some(this._value);

  final T _value;

  @override
  TResult fold<TResult>({
    required TResult Function(T value) some,
    required TResult Function() none,
  }) => some(_value);

  /// A short line for the log: `some(` and the value's own line `)`.
  @override
  String toString() => 'some($_value)';
}

/// The optional that holds nothing.
///
/// Null Object pattern: it stands for "nothing" and always takes the `none`
/// branch, so no caller checks for a missing value.
final class _None<T> implements Optional<T> {
  const _None();

  @override
  TResult fold<TResult>({
    required TResult Function(T value) some,
    required TResult Function() none,
  }) => none();

  /// A short line for the log: `none`.
  @override
  String toString() => 'none';
}
