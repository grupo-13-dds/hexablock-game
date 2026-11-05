/// A source of random numbers, so the domain never calls the system generator.
///
/// A port: tests give it a fixed seed or a scripted sequence.
abstract interface class IRandomSource {
  /// A number from 0 up to, but not including, [max], which must be positive.
  int nextInt(int max);
}
