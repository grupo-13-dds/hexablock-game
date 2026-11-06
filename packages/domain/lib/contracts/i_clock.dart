/// A source of time, so the domain never reads the system clock.
///
/// A port: the outer layers implement it, tests replace it with a fake.
abstract interface class IClock {
  /// The time elapsed since some fixed origin; only differences matter.
  Duration now();
}
