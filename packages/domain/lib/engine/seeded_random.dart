import '../contracts/i_random_source.dart';

/// A deterministic random generator: the same seed gives the same sequence.
///
/// A game state holds it as an [IRandomSource] and copies it with itself.
///
/// Prototype pattern: a clone continues from the same point without moving
/// this one, so a snapshot of a state keeps what comes next, and undo and
/// redo replay the same pieces.
///
/// mulberry32 pseudo-random generator.
/// Algorithm by Tommy Ettinger (public domain, https://github.com/bryc/code/blob/master/jshash/PRNGs.md).
/// This Dart implementation was written with AI assistance (Claude) and must be
/// reviewed and tested by the team (AI-02).
final class SeededRandom implements IRandomSource {
  /// Creates a generator from [seed], reduced to 32 bits.
  SeededRandom(int seed) : this._(seed & _mask, seed & _mask, 0);

  SeededRandom._(this.seed, this._state, this._step);

  static const int _mask = 0xFFFFFFFF;

  /// What mulberry32 adds to its state on each draw.
  static const int _increment = 0x6D2B79F5;

  @override
  final int seed;

  int _state;
  int _step;

  @override
  int get step => _step;

  /// A generator from [seed] with [step] numbers already drawn.
  ///
  /// Each draw adds the same constant to the state, so the state after
  /// [step] draws is the seed plus [step] times that constant, reduced to 32
  /// bits: no draw is replayed.
  ///
  /// Throws [ArgumentError] when [step] is negative.
  @override
  SeededRandom at({required int seed, required int step}) {
    if (step < 0) {
      throw ArgumentError.value(step, 'step', 'must not be negative');
    }
    final start = seed & _mask;
    final moved = ((step & _mask) * _increment) & _mask;
    return SeededRandom._(start, (start + moved) & _mask, step);
  }

  /// The next 32-bit unsigned number of the sequence.
  int nextUint32() {
    _step++;
    _state = (_state + _increment) & _mask;
    var t = _state;
    t = _imul(t ^ (t >> 15), t | 1);
    t = ((t + _imul(t ^ (t >> 7), t | 61)) & _mask) ^ t;
    return (t ^ (t >> 14)) & _mask;
  }

  /// Takes the modulo of a 32-bit number; the bias is negligible for the small
  /// ranges a game uses.
  @override
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max', 'must be positive');
    return nextUint32() % max;
  }

  @override
  SeededRandom clone() => SeededRandom._(seed, _state, _step);

  /// 32-bit integer multiplication (JavaScript Math.imul) on unsigned values,
  /// split into 16-bit halves so no product overflows.
  static int _imul(int a, int b) {
    final ah = (a >> 16) & 0xFFFF;
    final al = a & 0xFFFF;
    return ((al * b) + (((ah * b) & 0xFFFF) << 16)) & _mask;
  }
}
