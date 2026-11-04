/// The capability of reporting how long a match has been played.
///
/// Interface Segregation: rules that need the time read only this.
abstract interface class ITimed {
  /// Playing time so far; paused time is not counted.
  Duration get elapsed;
}
